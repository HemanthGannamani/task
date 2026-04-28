const admin = require('firebase-admin');
const logger = require('./logger');

let firebaseAdmin = null;

try {
  let serviceAccount;
  try {
    // Try loading from the local key file first
    serviceAccount = require('../serviceAccountKey.json');
    logger.info('Firebase Admin: Loading from serviceAccountKey.json');
  } catch (err) {
    // Fallback to environment variables
    if (process.env.FIREBASE_PROJECT_ID && process.env.FIREBASE_PRIVATE_KEY && process.env.FIREBASE_CLIENT_EMAIL) {
      serviceAccount = {
        projectId: process.env.FIREBASE_PROJECT_ID,
        privateKey: process.env.FIREBASE_PRIVATE_KEY.replace(/\\n/g, '\n'),
        clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
      };
      logger.info('Firebase Admin: Loading from environment variables');
    }
  }

  if (serviceAccount) {
    firebaseAdmin = admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
    logger.info('Firebase Admin initialized successfully');
  } else {
    logger.warn('Firebase Admin NOT initialized: Missing configuration (serviceAccountKey.json or environment variables)');
  }
} catch (error) {
  logger.error(`Firebase Admin initialization error: ${error.message}`);
}

module.exports = firebaseAdmin;
