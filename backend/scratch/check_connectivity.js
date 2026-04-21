const sequelize = require('../config/database');
const admin = require('firebase-admin');
const path = require('path');
const dotenv = require('dotenv');

let Sentry;
try {
  Sentry = require("@sentry/node");
} catch (e) {
  try {
    Sentry = require("sentry-node");
  } catch (e2) {
    Sentry = null;
  }
}

dotenv.config();

async function checkConnections() {
  console.log('--- BACKEND CONNECTIVITY AUDIT ---');
  console.log(`Time: ${new Date().toISOString()}`);
  console.log(`Host: ${require('os').hostname()}`);
  console.log('----------------------------------');

  // 1. Database Connectivity
  try {
    await sequelize.authenticate();
    console.log('✅ DATABASE: Connection successful.');
    const tables = await sequelize.getQueryInterface().showAllTables();
    console.log(`   - Dialect: ${sequelize.getDialect()}`);
    console.log(`   - Tables Found: ${tables.length}`);
  } catch (err) {
    console.log('❌ DATABASE: Connection failed:', err.message);
  }

  // 2. Firebase Admin Connectivity
  if (admin.apps.length > 0) {
    console.log('✅ FIREBASE: Initialized (Real).');
  } else {
    // Check if it's missing or using environment fallback
    const hasServiceAccount = require('fs').existsSync(path.join(__dirname, '../serviceAccountKey.json'));
    const hasEnvKeys = !!(process.env.FIREBASE_PROJECT_ID && process.env.FIREBASE_PRIVATE_KEY);
    
    if (hasServiceAccount || hasEnvKeys) {
      console.log('⚠️ FIREBASE: Config exists but initialization FAILED (Check keys/permissions).');
    } else {
      console.log('ℹ️ FIREBASE: Not configured (Missing keys). Falling back to MOCK mode.');
    }
  }

  // 3. Payment Gateways
  const hasRazorpay = !!(process.env.RAZORPAY_KEY_ID && process.env.RAZORPAY_KEY_SECRET);
  const hasStripe = !!process.env.STRIPE_SECRET_KEY;

  console.log(`${hasRazorpay ? '✅' : '❌'} RAZORPAY: ${hasRazorpay ? 'Configured' : 'NOT configured'}`);
  console.log(`${hasStripe ? '✅' : '❌'} STRIPE: ${hasStripe ? 'Configured' : 'NOT configured'}`);

  // 4. Monitoring & Logging
  const hasSentry = !!process.env.SENTRY_DSN;
  console.log(`${hasSentry ? '✅' : '❌'} SENTRY: ${hasSentry ? 'Configured' : 'NOT configured'}`);

  // 5. External Email
  const hasSendGrid = !!process.env.SENDGRID_API_KEY;
  console.log(`${hasSendGrid ? '✅' : '❌'} SENDGRID: ${hasSendGrid ? 'Configured' : 'NOT configured'}`);

  console.log('----------------------------------');
  console.log('AUDIT COMPLETE');
  process.exit(0);
}

checkConnections();
