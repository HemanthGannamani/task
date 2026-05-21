const { Worker } = require('bullmq');
const Redis = require('ioredis');
const EmailService = require('../services/emailService');
const logger = require('../config/logger');

const redisConnection = new Redis(process.env.REDIS_URL, {
  maxRetriesPerRequest: null,
  retryStrategy: () => null
});
redisConnection.on('error', (err) => {
  logger.warn('Worker Redis connection error. Running without Redis.');
});

/**
 * Enterprise BullMQ Worker
 * Processes background tasks from Redis queues
 */
const emailWorker = new Worker('emails', async (job) => {
  const { type, email, otp, link } = job.data;
  
  logger.info(`Processing job ${job.id} of type ${type} for ${email}`);

  switch (type) {
    case 'MFA_OTP':
      await EmailService.sendMfaOtp(email, otp);
      break;
    case 'RECOVERY':
      await EmailService.sendRecoveryEmail(email, link);
      break;
    default:
      logger.warn(`Unknown job type: ${type}`);
  }
}, { 
  connection: redisConnection,
  concurrency: 5 // Process up to 5 emails simultaneously
});

emailWorker.on('completed', (job) => {
  logger.info(`Job ${job.id} completed successfully`);
});

emailWorker.on('failed', (job, err) => {
  logger.error(`Job ${job.id} failed: ${err.message}`);
});

module.exports = emailWorker;
