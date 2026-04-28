const otplib = require('otplib');
const qrcode = require('qrcode');
const { encrypt, decrypt } = require('../utils/encryption');

class MfaService {
  /**
   * Generate a new MFA secret and QR code for enrollment
   * @param {string} userIdentifier (Email or Phone)
   */
  static async generateSecret(userIdentifier) {
    const secret = otplib.authenticator.generateSecret();
    const otpauth = otplib.authenticator.keyuri(
      userIdentifier,
      'Antigravity Admin',
      secret
    );
    const qrCodeDataUrl = await qrcode.toDataURL(otpauth);

    return {
      secret, // To be stored encrypted in DB
      qrCodeDataUrl
    };
  }

  /**
   * Verify a TOTP token against a secret
   * @param {string} token 
   * @param {string} encryptedSecret 
   */
  static verifyToken(token, encryptedSecret) {
    try {
      const secret = decrypt(encryptedSecret);
      return otplib.authenticator.check(token, secret);
    } catch (error) {
      console.error('MFA Verification Error:', error.message);
      return false;
    }
  }

  /**
   * Generate backup codes for recovery
   */
  static generateBackupCodes(count = 10) {
    const codes = [];
    for (let i = 0; i < count; i++) {
      // Generate a random 8-character alphanumeric code
      const code = Math.random().toString(36).substring(2, 10).toUpperCase();
      codes.push(code);
    }
    return codes;
  }
}

module.exports = MfaService;
