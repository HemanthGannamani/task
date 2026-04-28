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
    if (!process.env.SENDGRID_API_KEY) {
      logger.warn(`[MOCK EMAIL] Recovery Link for ${email}: ${link}`);
      return;
    }

    const msg = {
      to: email,
      from: process.env.EMAIL_FROM || 'security@antigravity.io',
      subject: 'Account Recovery Request',
      text: `Click this link to recover your account: ${link}. This link expires in 30 minutes.`,
      html: `
        <div style="font-family: sans-serif; max-width: 500px; margin: auto; padding: 20px; border: 1px solid #eee; border-radius: 10px;">
          <h2 style="color: #2563eb;">Account Recovery</h2>
          <p>We received a request to recover your account. Click the button below to proceed:</p>
          <div style="text-align: center; margin: 30px 0;">
            <a href="${link}" style="background-color: #2563eb; color: white; padding: 12px 24px; text-decoration: none; border-radius: 6px; font-weight: bold;">Recover Account</a>
          </div>
          <p style="color: #6b7280; font-size: 14px;">
            If you did not request this, you can safely ignore this email.
          </p>
        </div>
      `,
    };

    try {
      await sgMail.send(msg);
      logger.info(`Recovery email sent to ${email}`);
    } catch (error) {
      logger.error(`SendGrid Error (Recovery): ${error.message}`);
      throw new Error('Failed to send recovery email');
    }
  }
}

module.exports = new EmailService();
