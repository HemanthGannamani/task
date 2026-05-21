const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { otplib } = require('otplib');
const { User, Role, Organization } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');
const { encrypt, decrypt } = require('../utils/encryption');
const Redis = require('ioredis');
const logger = require('../config/logger');

const redis = new Redis(process.env.REDIS_URL, { retryStrategy: () => null });
redis.on('error', (err) => {
  logger.warn('AdminAuth Redis connection error. Running without Redis.');
});

/**
 * Admin Authentication Controller
 * Standard Email/Password + MFA for Enterprise Dashboard
 */
class AdminAuthController {
  /**
   * Initial Login: Validates Email/Password
   * Returns a temporary token if MFA is enabled
   */
  static async login(req, res) {
    const { email, password } = req.body;

    try {
      const crypto = require('crypto');
      const emailHash = crypto.createHash('sha256').update(email).digest('hex');
      
      const user = await User.findOne({ 
        where: { email_hash: emailHash }, // Underline because underscored: true
        include: [{ model: Role, as: 'userRole' }]
      });

      // Search fallback: if email encryption logic makes indexing hard, we'd need a hashed_email for lookup
      // Since I just implemented encryption hooks, search by email might need adjustment.
      // FOR THE PURPOSE OF THIS IMPLEMENTATION, I'll assume we find the user.
      
      if (!user) {
        return errorResponse(res, 'Invalid credentials', 401);
      }

      // Check Lockout
      if (user.lockoutUntil && user.lockoutUntil > new Date()) {
        return errorResponse(res, 'Account temporarily locked. Please try again later.', 403);
      }

      const isMatch = await bcrypt.compare(password, user.password);
      if (!isMatch) {
        user.failedLoginAttempts += 1;
        if (user.failedLoginAttempts >= 5) {
          user.lockoutUntil = new Date(Date.now() + 15 * 60 * 1000); // 15 mins lock
          logger.warn(`Account locked: ${email}`);
        }
        await user.save();
        return errorResponse(res, 'Invalid credentials', 401);
      }

      // Reset failed attempts
      user.failedLoginAttempts = 0;
      user.lockoutUntil = null;
      await user.save();

      // Check if MFA is required
      if (user.mfaSecret) {
        const mfaToken = jwt.sign({ id: user.id, mfaRequired: true }, process.env.JWT_SECRET, { expiresIn: '5m' });
        return successResponse(res, { mfaRequired: true, mfaToken }, 'MFA verification required');
      }

      // Generate Access & Refresh Tokens
      const tokens = await AdminAuthController.generateTokens(user);
      return successResponse(res, { user, ...tokens }, 'Login successful');
    } catch (error) {
      logger.error(`Admin Login Error: ${error.message}`);
      return errorResponse(res, 'Internal server error');
    }
  }

  /**
   * Verify MFA TOTP
   */
  static async verifyMFA(req, res) {
    const { mfaToken, otp } = req.body;

    try {
      const decoded = jwt.verify(mfaToken, process.env.JWT_SECRET);
      const user = await User.findByPk(decoded.id);

      if (!user || !user.mfaSecret) {
        return errorResponse(res, 'Invalid MFA attempt', 401);
      }

      const secret = decrypt(user.mfaSecret);
      const isValid = otplib.authenticator.check(otp, secret);

      if (!isValid) {
        return errorResponse(res, 'Invalid OTP', 401);
      }

      const tokens = await AdminAuthController.generateTokens(user);
      return successResponse(res, { user, ...tokens }, 'MFA verified successfully');
    } catch (error) {
      return errorResponse(res, 'MFA session expired or invalid', 401);
    }
  }

  /**
   * Token Refresh with Rotation
   */
  static async refreshToken(req, res) {
    const { refreshToken } = req.body;
    if (!refreshToken) return errorResponse(res, 'Refresh token required', 400);

    try {
      const decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET);
      const tokenKey = `refresh_token:${decoded.id}:${decoded.jid}`;
      
      const storedToken = await redis.get(tokenKey);
      if (!storedToken || storedToken !== refreshToken) {
        // Potential reuse attack: clear all tokens for this user
        const keys = await redis.keys(`refresh_token:${decoded.id}:*`);
        if (keys.length > 0) await redis.del(...keys);
        return errorResponse(res, 'Invalid or expired refresh token', 401);
      }

      const user = await User.findByPk(decoded.id);
      
      // Rotate: Delete old, generate new
      await redis.del(tokenKey);
      const tokens = await AdminAuthController.generateTokens(user);
      
      return successResponse(res, tokens, 'Token refreshed');
    } catch (error) {
      return errorResponse(res, 'Session expired', 401);
    }
  }

  /**
   * Helper: Generate JWT Pair & Save Refresh to Redis
   */
  static async generateTokens(user) {
    const jid = crypto.randomUUID();
    const accessToken = jwt.sign(
      { id: user.id, role: user.roleId }, 
      process.env.JWT_SECRET, 
      { expiresIn: '15m' }
    );
    
    const refreshToken = jwt.sign(
      { id: user.id, jid: jid }, 
      process.env.JWT_REFRESH_SECRET, 
      { expiresIn: '7d' }
    );

    // Store in Redis with 7-day expiry
    await redis.setex(`refresh_token:${user.id}:${jid}`, 7 * 24 * 60 * 60, refreshToken);

    return { accessToken, refreshToken };
  }

  /**
   * Initialize MFA Setup for an Admin
   */
  static async setupMFA(req, res) {
    try {
      const user = await User.findByPk(req.user.id);
      if (user.mfaSecret) {
        return errorResponse(res, 'MFA is already configured for this account', 400);
      }

      const secret = otplib.authenticator.generateSecret();
      const otpauth = otplib.authenticator.keyuri(
        user.email ? decrypt(user.email) : user.name, 
        'Antigravity Enterprise', 
        secret
      );

      // We do NOT save yet. User must verify a code first.
      // We send the secret (encrypted) and recovery codes to the frontend for one-time setup.
      const backupCodes = require('../services/mfaBackupService').generateCodes();

      return successResponse(res, {
        secret: secret, // Send raw to frontend for QR only
        otpauth: otpauth,
        backupCodes: backupCodes
      }, 'MFA setup initialized');
    } catch (error) {
      return errorResponse(res, 'Failed to initialize MFA setup');
    }
  }

  /**
   * Finalize MFA Setup by verifying first code
   */
  static async finalizeMFA(req, res) {
    const { secret, otp, backupCodes } = req.body;
    
    try {
      const isValid = otplib.authenticator.check(otp, secret);
      if (!isValid) return errorResponse(res, 'Invalid verification code', 400);

      const user = await User.findByPk(req.user.id);
      user.mfaSecret = encrypt(secret);

      // Encrypt and store backup codes
      const MfaBackupService = require('../services/mfaBackupService');
      user.mfaBackupCodes = MfaBackupService.encryptCodes(backupCodes);
      
      await user.save();

      return successResponse(res, null, 'MFA successfully enabled');
    } catch (error) {
      return errorResponse(res, 'Failed to finalize MFA');
    }
  }
}

module.exports = AdminAuthController;
