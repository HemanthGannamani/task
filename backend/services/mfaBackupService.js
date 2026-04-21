const crypto = require('crypto');
const { encrypt, decrypt } = require('../utils/encryption');

/**
 * MFA Backup Code Service
 * Generates and manages recovery codes for lost devices
 */
class MfaBackupService {
  /**
   * Generate 10 random recovery codes
   */
  static generateCodes() {
    const codes = [];
    for (let i = 0; i < 10; i++) {
      codes.push(crypto.randomBytes(4).toString('hex').toUpperCase());
    }
    return codes;
  }

  /**
   * Encrypt codes for storage in DB
   */
  static encryptCodes(codes) {
    return encrypt(JSON.stringify(codes));
  }

  /**
   * Decrypt and verify a code
   */
  static verifyAndConsumeCode(storedBundle, providedCode) {
    if (!storedBundle || !providedCode) return { isValid: false };

    const codes = JSON.parse(decrypt(storedBundle));
    const index = codes.indexOf(providedCode.toUpperCase());

    if (index === -1) {
      return { isValid: false };
    }

    // Consume the code
    codes.splice(index, 1);
    
    return {
      isValid: true,
      remainingCodesBundle: MfaBackupService.encryptCodes(codes)
    };
  }
}

module.exports = MfaBackupService;
