const admin = require('firebase-admin');
const { NotificationPreference } = require('../models');

const sendPushNotification = async (token, title, body, data = {}, userId = null) => {
  if (!token) return;

  if (userId) {
    try {
      const prefs = await NotificationPreference.findOne({ where: { userId } });
      if (prefs && !prefs.pushAlerts) {
        console.log(`[PUSH BLOCKED] User ${userId} has push alerts disabled.`);
        return;
      }
    } catch (e) {
      console.error('[PUSH PREF CHECK ERROR]', e);
    }
  }

  const message = {
    notification: {
      title,
      body,
    },
    data,
    token,
  };

  try {
    // Check if Firebase is initialized
    if (admin.apps.length === 0) {
      console.log(`[MOCK NOTIFICATION] To: ${token} | Title: ${title} | Body: ${body}`);
      return;
    }

    const response = await admin.messaging().send(message);
    console.log('Successfully sent message:', response);
  } catch (error) {
    console.error('Error sending message:', error);
  }
};

const sendToTopic = async (topic, title, body, data = {}) => {
  const message = {
    notification: {
      title,
      body,
    },
    data,
    topic,
  };

  try {
    const response = await admin.messaging().send(message);
    console.log('Successfully sent topic message:', response);
  } catch (error) {
    console.error('Error sending topic message:', error);
  }
};

module.exports = {
  sendPushNotification,
  sendToTopic
};
