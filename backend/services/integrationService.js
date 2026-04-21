/**
 * Integration Service for Slack, Google Calendar, and WhatsApp
 */
const axios = require('axios');

const sendSlackNotification = async (webhookUrl, message) => {
  try {
    if (!webhookUrl) return;
    await axios.post(webhookUrl, { text: message });
    console.log('Slack notification sent.');
  } catch (error) {
    console.error('Slack Integration Error:', error.message);
  }
};

const syncToGoogleCalendar = async (accessToken, task) => {
  try {
    if (!accessToken) return;
    // Placeholder for Google Calendar API Call
    console.log(`Syncing task "${task.title}" to Google Calendar.`);
  } catch (error) {
    console.error('Google Calendar Error:', error.message);
  }
};

const sendWhatsAppAlert = async (phone, message) => {
  try {
    // Integration for Wati, Twilio, or official Business API
    console.log(`WhatsApp Alert sent to ${phone}: ${message}`);
  } catch (error) {
    console.error('WhatsApp Error:', error.message);
  }
};

module.exports = {
  sendSlackNotification,
  syncToGoogleCalendar,
  sendWhatsAppAlert
};
