const { Queue } = require('bullmq');
const IORedis = require('ioredis');

const connection = new IORedis({
  host: process.env.REDIS_HOST || 'localhost',
  port: process.env.REDIS_PORT || 6379,
  maxRetriesPerRequest: null,
});

const emailQueue = new Queue('emailQueue', { connection });
const notificationQueue = new Queue('notificationQueue', { connection });
const reportQueue = new Queue('reportQueue', { connection });

console.log('BullMQ Queues initialized with Redis.');

module.exports = {
  emailQueue,
  notificationQueue,
  reportQueue,
  connection
};
