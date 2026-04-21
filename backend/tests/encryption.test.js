const { encrypt, decrypt, validateKey } = require('../utils/encryption');

// Set a dummy 32-byte key for testing
process.env.ENCRYPTION_KEY = '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

describe('Encryption Utility (AES-256-GCM)', () => {
  test('should validate encryption key successfully', () => {
    expect(() => validateKey()).not.toThrow();
  });

  test('should encrypt and decrypt correctly', () => {
    const originalText = 'Sensitive data 123';
    const bundle = encrypt(originalText);
    
    expect(bundle).not.toBe(originalText);
    expect(typeof bundle).toBe('string');
    
    const decrypted = decrypt(bundle);
    expect(decrypted).toBe(originalText);
  });

  test('should return null for invalid bundle', () => {
    expect(decrypt('invalid-bundle')).toBe(null);
    expect(decrypt(null)).toBe(null);
  });

  test('should detect tampering with ciphertext', () => {
    const bundle = JSON.parse(encrypt('secret'));
    bundle.ciphertext = 'tampered-data';
    
    const decrypted = decrypt(JSON.stringify(bundle));
    expect(decrypted).toBe(null); // GCM should fail auth
  });

  test('should detect tampering with authTag', () => {
    const bundle = JSON.parse(encrypt('secret'));
    bundle.authTag = '00000000000000000000000000000000';
    
    const decrypted = decrypt(JSON.stringify(bundle));
    expect(decrypted).toBe(null); // GCM should fail auth
  });

  test('should use different IVs for the same plaintext', () => {
    const text = 'test';
    const bundle1 = JSON.parse(encrypt(text));
    const bundle2 = JSON.parse(encrypt(text));
    
    expect(bundle1.iv).not.toBe(bundle2.iv);
    expect(bundle1.ciphertext).not.toBe(bundle2.ciphertext);
  });
});
