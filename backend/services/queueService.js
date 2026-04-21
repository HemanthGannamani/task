const logger = require('../config/logger');

/**
 * Enterprise Job Queue Management via BullMQ
 * Handles async tasks like Notifications, Emails, and Heavy Exports
 */
class QueueService {
  constructor() {
    this.useRedis = false;
    this.queues = {};
    
    // Only attempt Redis connection if in production or explicitly requested
    if (process.env.NODE_ENV === 'production' && process.env.REDIS_URL) {
      try {
        const { Queue } = require('bullmq');
        const Redis = require('ioredis');
        this.redisConnection = new Redis(process.env.REDIS_URL, { maxRetriesPerRequest: null });
        this.redisConnection.on('error', (err) => {
          console.warn('QueueService: Redis connection error. Switching to Mock mode.');
          this.useRedis = false;
        });

        this.queues = {
          notifications: new Queue('notifications', { connection: this.redisConnection }),
          emails: new Queue('emails', { connection: this.redisConnection }),
          reports: new Queue('reports', { connection: this.redisConnection }),
        };
        this.useRedis = true;
      } catch (e) {
        console.warn('QueueService: BullMQ/Redis initialization failed. Using Mock mode.');
      }
    } else {
      console.log('QueueService: Development mode. Running in Mock mode (no Redis).');
    }
  }

  async addJob(queueName, jobName, data, options = {}) {
    if (!this.useRedis) {
      logger.info(`[MOCK QUEUE] Job added to ${queueName}: ${jobName} (Data: ${JSON.stringify(data)})`);
      return { id: 'mock-' + Date.now() };
    }
    const queue = this.queues[queueName];
    if (!queue) throw new Error(`Queue ${queueName} not found`);

    const defaultOptions = {
      attempts: 3,
      backoff: {
        type: 'exponential',
        delay: 5000,
      },
      removeOnComplete: true,
      removeOnFail: false,
      jobId: options.idempotencyKey, // Prevents duplicate jobs
    };

    try {
      const job = await queue.add(jobName, data, { ...defaultOptions, ...options });
      logger.info(`Job added to ${queueName}: ${job.id}`);
      return job;
    } catch (error) {
      logger.error(`Failed to add job to ${queueName}: ${error.message}`);
      throw error;
    }
  }
}

module.exports = new QueueService();
