const admin = require('firebase-admin');

const sendPushNotification = async (token, title, body, data = {}) => {
  if (!token) return;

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
