const { Queue } = require('bullmq');
const IORedis = require('ioredis');

const connection = new IORedis({
  host: process.env.REDIS_HOST || 'localhost',
  port: process.env.REDIS_PORT || 6379,
  maxRetriesPerRequest: null,
  retryStrategy: () => null
});
connection.on('error', (err) => {
  console.warn('queueProvider Redis connection error. Running without Redis.');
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
