const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

// Set default test variables if not in .env
process.env.ENCRYPTION_KEY = process.env.ENCRYPTION_KEY || '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
process.env.JWT_SECRET = process.env.JWT_SECRET || 'test-secret';
process.env.JWT_REFRESH_SECRET = process.env.JWT_REFRESH_SECRET || 'test-refresh-secret';
process.env.REDIS_URL = process.env.REDIS_URL || 'redis://localhost:6379';
process.env.DB_DIALECT = 'sqlite';
process.env.DB_STORAGE = ':memory:';
process.env.NODE_ENV = 'test';

// ── Mock External Dependencies ───────────────────────────────────────────────
jest.mock('ioredis', () => {
  return jest.fn().mockImplementation(() => ({
    on: jest.fn(),
    setex: jest.fn().mockResolvedValue('OK'),
    get: jest.fn().mockResolvedValue(null),
    del: jest.fn().mockResolvedValue(1),
    defineCommand: jest.fn(),
  }));
});

jest.mock('bullmq', () => ({
  Queue: jest.fn().mockImplementation(() => ({
    add: jest.fn().mockResolvedValue({ id: 'mock-job-id' }),
  })),
  Worker: jest.fn().mockImplementation(() => ({
    on: jest.fn(),
  })),
}));

jest.mock('@sendgrid/mail', () => ({
  setApiKey: jest.fn(),
  send: jest.fn().mockResolvedValue([{ statusCode: 202 }]),
}));

jest.mock('../services/queueService', () => ({
  queues: {
    emails: { add: jest.fn() }
  },
  addEmailJob: jest.fn()
}));

jest.mock('rate-limit-redis', () => {
  const mockStore = jest.fn().mockImplementation(function() {
    this.init = jest.fn();
    this.increment = jest.fn().mockResolvedValue({ totalHits: 1, resetTime: new Date() });
    this.decrement = jest.fn();
    this.resetKey = jest.fn();
  });
  return { default: mockStore };
});

jest.mock('uuid', () => ({
  v4: jest.fn().mockReturnValue('mock-uuid-v4'),
}));

jest.mock('razorpay', () => {
  return jest.fn().mockImplementation(() => ({
    orders: { create: jest.fn() },
    payments: { fetch: jest.fn() },
  }));
});

jest.mock('stripe', () => {
  return jest.fn().mockImplementation(() => ({
    checkout: { sessions: { create: jest.fn() } },
  }));
});

jest.mock('firebase-admin', () => ({
  apps: [],
  initializeApp: jest.fn(),
  credential: { cert: jest.fn() },
  messaging: jest.fn().mockReturnValue({
    send: jest.fn(),
  }),
}));

jest.mock('otplib', () => ({
  otplib: {
    authenticator: {
      generateSecret: jest.fn().mockReturnValue('KVKFKRCPNZQUYMLXOVYDSQKJKZDTIN6T'),
      keyuri: jest.fn().mockReturnValue('otpauth://totp/Antigravity:test@test.com?secret=KVKFKRCPNZQUYMLXOVYDSQKJKZDTIN6T&issuer=Antigravity'),
      check: jest.fn().mockReturnValue(true),
    }
  }
}));

jest.mock('@bull-board/api', () => ({
  createBullBoard: jest.fn()
}));

jest.mock('@bull-board/api/bullMQAdapter', () => ({
  BullMQAdapter: jest.fn().mockImplementation(() => ({}))
}));

jest.mock('@bull-board/express', () => ({
  ExpressAdapter: jest.fn().mockImplementation(() => ({
    setBasePath: jest.fn(),
    getRouter: jest.fn().mockReturnValue((req, res) => res.send('Mock Bull Board')),
  }))
}));
// ────────────────────────────────────────────────────────────────────────────
