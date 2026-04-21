const sgMail = require('@sendgrid/mail');
const logger = require('../config/logger');

if (process.env.SENDGRID_API_KEY) {
  sgMail.setApiKey(process.env.SENDGRID_API_KEY);
}

/**
 * Enterprise Email Service
 * Powered by SendGrid for reliable delivery
 */
class EmailService {
  /**
   * Send an MFA One-Time Password
   */
  async sendMfaOtp(email, otp) {
    if (!process.env.SENDGRID_API_KEY) {
      logger.warn(`[MOCK EMAIL] OTP for ${email}: ${otp}`);
      return;
    }

    const msg = {
      to: email,
      from: process.env.EMAIL_FROM || 'security@antigravity.io',
      subject: 'Your Admin MFA Verification Code',
      text: `Your verification code is: ${otp}. It will expire in 10 minutes.`,
      html: `
        <div style="font-family: sans-serif; max-width: 500px; margin: auto; padding: 20px; border: 1px solid #eee; border-radius: 10px;">
          <h2 style="color: #16a34a;">Admin Verification</h2>
          <p>Please use the following code to complete your login:</p>
          <div style="font-size: 32px; font-weight: bold; letter-spacing: 5px; text-align: center; padding: 20px; background: #f9fafb; border-radius: 8px; color: #111827;">
            ${otp}
          </div>
          <p style="color: #6b7280; font-size: 14px; margin-top: 20px;">
            If you didn't request this, please secure your account immediately.
          </p>
        </div>
      `,
    };

    try {
      await sgMail.send(msg);
      logger.info(`MFA OTP email sent to ${email}`);
    } catch (error) {
      logger.error(`SendGrid Error: ${error.message}`);
      throw new Error('Failed to send MFA email');
    }
  }

  /**
   * Send Account Recovery Information
   */
  async sendRecoveryEmail(email, link) {
    // Implementation for password reset or MFA recovery
  }
}

module.exports = new EmailService();
