const { User } = require('../models');
const crypto = require('crypto');
const { encrypt } = require('../utils/encryption');
const logger = require('../config/logger');

/**
 * Migration Script: Sync Hashes & Encryption
 * run with: node scripts/syncHashes.js
 */
async function syncData() {
  try {
    console.log('--- Starting Data Synchronization ---');
    const users = await User.findAll();
    
    let updatedCount = 0;
    for (const user of users) {
      let changed = false;
      
      // If encrypted fields look like plain text (no JSON curly brace), encrypt them
      // Note: Our encrypt() returns a JSON string starting with {"ciphertext"...
      
      if (user.phone && !user.phone.startsWith('{')) {
        const plainPhone = user.phone;
        user.phoneHash = crypto.createHash('sha256').update(plainPhone).digest('hex');
        user.phone = encrypt(plainPhone);
        changed = true;
      }
      
      if (user.email && !user.email.startsWith('{')) {
        const plainEmail = user.email;
        user.emailHash = crypto.createHash('sha256').update(plainEmail).digest('hex');
        user.email = encrypt(plainEmail);
        changed = true;
      }

      if (changed) {
        await user.save();
        updatedCount++;
      }
    }

    console.log(`Successfully synchronized ${updatedCount} users.`);
    process.exit(0);
  } catch (error) {
    console.error('Migration failed:', error);
    process.exit(1);
  }
}

syncData();
