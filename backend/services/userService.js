const { User } = require('../models');
const { decrypt, maskData } = require('../utils/encryption');

class UserService {
  /**
   * Get user by ID with optional full decryption
   * @param {string} id User UUID
   * @param {boolean} isAuthorized Whether to fully decrypt sensitive fields
   */
  static async getUserById(id, isAuthorized = false) {
    const user = await User.findByPk(id);
    if (!user) return null;

    const userData = user.toJSON();
    
    // Decrypt and selectively mask
    if (userData.phone) {
      const decryptedPhone = decrypt(userData.phone);
      userData.phone = isAuthorized ? decryptedPhone : maskData(decryptedPhone, 'phone');
    }
    
    if (userData.email) {
      const decryptedEmail = decrypt(userData.email);
      userData.email = isAuthorized ? decryptedEmail : maskData(decryptedEmail, 'email');
    }

    return userData;
  }

  /**
   * Standardized user data for API responses
   * Ensures sensitive fields are NEVER returned in raw ciphertext
   */
  static async formatUserResponse(user, requesterRole) {
    const isHighLevelAdmin = ['super_admin', 'admin'].includes(requesterRole);
    
    const userData = typeof user.toJSON === 'function' ? user.toJSON() : user;

    if (userData.phone) {
      const decrypted = decrypt(userData.phone);
      userData.phone = isHighLevelAdmin ? decrypted : maskData(decrypted, 'phone');
    }

    if (userData.email) {
      const decrypted = decrypt(userData.email);
      userData.email = isHighLevelAdmin ? decrypted : maskData(decrypted, 'email');
    }

    return userData;
  }
}

module.exports = UserService;
