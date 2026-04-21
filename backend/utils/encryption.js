const crypto = require('crypto');
const logger = require('../config/logger');

/**
 * AES-256-GCM Encryption Utility
 * This module is designed with a KMS-ready abstraction.
 * Currently uses environment-based key management.
 */

const ALGORITHM = 'aes-256-gcm';
const IV_LENGTH = 12; // GCM recommended IV length
const KEY_LENGTH = 32; // 256-bits
const CURRENT_KEY_VERSION = 1;

/**
 * Validates the encryption key on startup
 */
function validateKey() {
  const key = process.env.ENCRYPTION_KEY;
  if (!key) {
    throw new Error('CRITICAL: ENCRYPTION_KEY is missing from environment variables.');
  }
  const keyBuffer = Buffer.from(key, 'hex');
  if (keyBuffer.length !== KEY_LENGTH) {
    throw new Error(`CRITICAL: ENCRYPTION_KEY must be exactly ${KEY_LENGTH} bytes (64 hex characters). Currently ${keyBuffer.length} bytes.`);
  }
}

/**
 * Encrypts a string using AES-256-GCM
 * Returns a JSON-stringified object containing { ciphertext, iv, authTag, version }
 */
function encrypt(text) {
  if (!text) return null;
  
  try {
    const keyStr = process.env.ENCRYPTION_KEY;
    if (!keyStr) console.error('[ENCRYPT] Missing ENCRYPTION_KEY in process.env');
    const key = Buffer.from(keyStr, 'hex');
    const iv = crypto.randomBytes(IV_LENGTH);
    const cipher = crypto.createCipheriv(ALGORITHM, key, iv);
    
    let encrypted = cipher.update(text, 'utf8', 'hex');
    encrypted += cipher.final('hex');
    
    const authTag = cipher.getAuthTag().toString('hex');
    
    return JSON.stringify({
      ciphertext: encrypted,
      iv: iv.toString('hex'),
      authTag: authTag,
      version: CURRENT_KEY_VERSION
    });
  } catch (error) {
    logger.error(`Encryption Error: ${error.message}`);
    throw new Error('Failed to encrypt data');
  }
}

/**
 * Decrypts a JSON bundle produced by the encrypt function
 */
function decrypt(encryptedBundle) {
  if (!encryptedBundle) return null;

  try {
    const { ciphertext, iv, authTag, version } = JSON.parse(encryptedBundle);
    
    // In the future, 'version' can be used to select different keys from a rotation history
    const key = Buffer.from(process.env.ENCRYPTION_KEY, 'hex');
    
    const decipher = crypto.createDecipheriv(
      ALGORITHM, 
      key, 
      Buffer.from(iv, 'hex')
    );
    
    decipher.setAuthTag(Buffer.from(authTag, 'hex'));
    
    let decrypted = decipher.update(ciphertext, 'hex', 'utf8');
    decrypted += decipher.final('utf8');
    
    return decrypted;
  } catch (error) {
    logger.error(`Decryption Error: ${error.message}`);
    // We return null or masked data on failure to prevent app crashes but preserve security
    return null; 
  }
}

/**
 * Masking utility for sensitive fields
 */
function maskData(text, type = 'phone') {
  if (!text) return '';
  
  if (type === 'email') {
    const [user, domain] = text.split('@');
    if (!domain) return '****';
    return `${user[0]}***@${domain}`;
  }
  
  if (type === 'phone') {
    return `****${text.slice(-4)}`;
  }
  
  return '****';
}

module.exports = {
  validateKey,
  encrypt,
  decrypt,
  maskData
};
