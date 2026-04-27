const dotenv = require('dotenv');
// Load environment variables IMMEDIATELY
dotenv.config();

const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const compression = require('compression');
const morgan = require('morgan');
const logger = require('./config/logger');
const sequelize = require('./config/database');

const admin = require('firebase-admin');
const path = require('path');
const http = require('http');
const socketService = require('./services/socketService');
const { errorResponse } = require('./utils/responseHandler');
const seedDB = require('./seeders');


const { validateKey } = require('./utils/encryption');

// ── Startup Validation (Fail-Fast) ───────────────────────────────────────────
const requiredEnvVars = [
  'DB_HOST', 'DB_NAME', 'DB_USER', 'ENCRYPTION_KEY', 
  'JWT_SECRET', 'JWT_REFRESH_SECRET', 'REDIS_URL'
];

requiredEnvVars.forEach(v => {
  if (!process.env[v]) {
    console.error(`CRITICAL: Environment variable ${v} is missing.`);
    process.exit(1);
  }
});

try {
  validateKey(); // Validates encryption key length and existence
} catch (e) {
  console.error(e.message);
  process.exit(1);
}
// ────────────────────────────────────────────────────────────────────────────

// Initialize Firebase Admin
try {
  let serviceAccount;
  try {
    serviceAccount = require('./serviceAccountKey.json');
    console.log('Firebase Admin: Loaded from serviceAccountKey.json.');
  } catch (err) {
    if (process.env.FIREBASE_PROJECT_ID && process.env.FIREBASE_PRIVATE_KEY && process.env.FIREBASE_CLIENT_EMAIL) {
      serviceAccount = {
        projectId: process.env.FIREBASE_PROJECT_ID,
        privateKey: process.env.FIREBASE_PRIVATE_KEY.replace(/\\n/g, '\n'),
        clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
      };
      console.log('Firebase Admin: Loaded from environment variables.');
    }
  }

  if (serviceAccount) {
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
    console.log('Firebase Admin initialized successfully.');
  } else {
    console.warn('Firebase Admin NOT initialized: Both serviceAccountKey.json and Firebase environment variables are missing.');
  }
} catch (error) {
  console.error('Firebase Admin initialization error:', error.message);
}

const { createBullBoard } = require('@bull-board/api');
const { BullMQAdapter } = require('@bull-board/api/bullMQAdapter');
const { ExpressAdapter } = require('@bull-board/express');
const QueueService = require('./services/queueService');

// ── Bull Board Setup (Requires Redis) ───────────────────────────────────────
let serverAdapter;
try {
  const { ExpressAdapter } = require('@bull-board/express');
  serverAdapter = new ExpressAdapter();
  serverAdapter.setBasePath('/admin/queues');

  if (useRedis && QueueService.queues && Object.keys(QueueService.queues).length > 0) {
    createBullBoard({
      queues: Object.values(QueueService.queues).map(q => new BullMQAdapter(q)),
      serverAdapter: serverAdapter,
    });
  }
} catch (e) {
  console.warn('Bull Board Setup skipped: Redis unavailable or configuration error.');
}
// ────────────────────────────────────────────────────────────────────────────

const app = express();

// Middleware
app.use(helmet());
app.use(cors());
app.use(compression());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(morgan('dev'));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// ── Rate Limiting ────────────────────────────────────────────────────────────
const isDev = process.env.NODE_ENV !== 'production';

// Setup Redis Client with Error Handling
let redisClient;
let useRedis = false;

if (process.env.REDIS_URL && !isDev) {
  try {
    const Redis = require('ioredis');
    redisClient = new Redis(process.env.REDIS_URL);
    redisClient.on('error', (err) => {
      console.warn('Redis Connection Error:', err.message);
      useRedis = false;
    });
    redisClient.on('connect', () => {
      console.log('Redis connected successfully.');
      useRedis = true;
    });
  } catch (e) {
    console.warn('Redis initialization failed. Falling back to in-memory store.');
  }
} else {
  console.log('Development Mode: Using in-memory store instead of Redis.');
}

// Global limiter
const globalLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, 
  max: isDev ? 1000 : 500,
  standardHeaders: true,
  legacyHeaders: false,
  store: useRedis && redisClient ? new RedisStore({
    sendCommand: (...args) => redisClient.call(...args),
  }) : undefined, // Falls back to default in-memory store
  message: { success: false, message: 'Too many requests. Please try again later.', retryAfter: '15 minutes' },
  skip: () => isDev && process.env.SKIP_RATE_LIMIT === 'true',
});

// Auth limiter — relaxed, covers login/register
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: isDev ? 100 : 30,
  standardHeaders: true,
  legacyHeaders: false,
  store: useRedis && redisClient ? new RedisStore({
    prefix: 'rl-auth:',
    sendCommand: (...args) => redisClient.call(...args),
  }) : undefined,
  message: { success: false, message: 'Too many login attempts. Please wait 15 minutes and try again.', retryAfter: '15 minutes' },
  handler: (req, res, options) => {
    logger.warn(`[RATE LIMIT] Auth blocked: IP=${req.ip} Path=${req.path}`);
    res.status(429).json(options.message);
  },
});

// OTP send limiter — strict
const otpLimiter = rateLimit({
  windowMs: 10 * 60 * 1000,
  max: isDev ? 50 : 5,
  standardHeaders: true,
  legacyHeaders: false,
  store: useRedis && redisClient ? new RedisStore({
    prefix: 'rl-otp:',
    sendCommand: (...args) => redisClient.call(...args),
  }) : undefined,
  message: { success: false, message: 'Too many OTP requests. Please wait 10 minutes before requesting another code.', retryAfter: '10 minutes' },
});

app.use(globalLimiter);
// ────────────────────────────────────────────────────────────────────────────

// Test database connection
sequelize.authenticate()
  .then(() => {
    console.log('Database connected successfully.');
  })
  .catch(err => {
    console.error('Unable to connect to the database:', err.message);
    if (err.name === 'SequelizeConnectionRefusedError') {
      console.warn('Is your MySQL server running? Please check your database service (XAMPP/standalone) and ensure it is on port 3306.');
    }
  });

// ── API Versioning (v1) ──────────────────────────────────────────────────────
const v1Router = express.Router();

// Routes (auth routes get their own rate limiter)
v1Router.use('/auth', authLimiter, require('./routes/authRoutes'));
v1Router.use('/tasks', require('./routes/taskRoutes'));
v1Router.use('/time-logs', require('./routes/timeLogRoutes'));
v1Router.use('/reports', require('./routes/reportRoutes'));
v1Router.use('/attendance', require('./routes/attendanceRoutes'));
v1Router.use('/analytics', require('./routes/analyticsRoutes'));
v1Router.use('/comments', require('./routes/commentRoutes'));
v1Router.use('/users', require('./routes/userRoutes'));
v1Router.use('/engagement', require('./routes/engagementRoutes'));
v1Router.use('/subscriptions', require('./routes/subscriptionRoutes'));
v1Router.use('/permissions', require('./routes/permissionRoutes'));
v1Router.use('/organizations', require('./routes/organizationRoutes'));
v1Router.use('/notifications', require('./routes/notificationRoutes'));
v1Router.use('/location', require('./routes/locationRoutes'));
v1Router.use('/subtasks', require('./routes/subtaskRoutes'));
v1Router.use('/workspaces', require('./routes/workspaceRoutes'));
v1Router.use('/payments', require('./routes/paymentRoutes'));
v1Router.use('/admin', require('./routes/adminRoutes'));

const { protect, authorize } = require('./middleware/auth');

app.use('/api/v1', v1Router);

// Monitor Queues (Super Admin Only)
if (useRedis && serverAdapter) {
  app.use('/admin/queues', protect, authorize('super_admin'), serverAdapter.getRouter());
}

// Health Check Endpoint for Monitoring & DevOps
app.get('/health', async (req, res) => {
  let dbStatus = 'unknown';
  let redisStatus = 'unknown';

  try {
    await sequelize.authenticate();
    dbStatus = 'connected';
  } catch (e) {
    dbStatus = 'disconnected';
  }

  try {
    const redis = new (require('ioredis'))(process.env.REDIS_URL);
    const pong = await redis.ping();
    redisStatus = pong === 'PONG' ? 'connected' : 'degraded';
    redis.disconnect();
  } catch (e) {
    redisStatus = 'disconnected';
  }

  const statusCode = (dbStatus === 'connected' && redisStatus === 'connected') ? 200 : 503;

  res.status(statusCode).json({
    status: statusCode === 200 ? 'healthy' : 'unhealthy',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    services: {
      database: dbStatus,
      redis: redisStatus,
      encryption: 'ready'
    }
  });
});
app.use('/api', v1Router); // Fallback

// Basic route
app.get('/', (req, res) => {
  res.json({ message: 'Welcome to Task Management API v1' });
});

// ── Error Handling ───────────────────────────────────────────────────────────
app.use((err, req, res, next) => {
  logger.error(`[ERROR] ${err.message}\n${err.stack}`);
  
  const status = err.status || 500;
  const message = err.message || 'Internal Server Error';
  
  return errorResponse(res, message, status, process.env.NODE_ENV === 'development' ? err.stack : null);
});

const PORT = process.env.PORT || 6050;

// Add any model columns missing from existing SQLite tables (safe migration)
const runSQLiteMigrations = async () => {
  const qi = sequelize.getQueryInterface();
  const { DataTypes } = require('sequelize');

  const migrations = {
    users: {
      email_hash:            { type: DataTypes.STRING,  allowNull: true },
      phone_hash:            { type: DataTypes.STRING,  allowNull: true },
      last_latitude:         { type: DataTypes.FLOAT,   allowNull: true },
      last_longitude:        { type: DataTypes.FLOAT,   allowNull: true },
      last_location_update:  { type: DataTypes.DATE,    allowNull: true },
      language_preference:   { type: DataTypes.STRING(5),  defaultValue: 'en',   allowNull: true },
      subscription_plan:     { type: DataTypes.STRING(20), defaultValue: 'Free', allowNull: true },
      fcm_token:             { type: DataTypes.STRING,  allowNull: true },
      current_streak:        { type: DataTypes.INTEGER, defaultValue: 0 },
      total_points:          { type: DataTypes.INTEGER, defaultValue: 0 },
      workspace_id:          { type: DataTypes.UUID,    allowNull: true },
    },
    workspaces: {
      name:                  { type: DataTypes.STRING,  allowNull: false },
      organization_id:       { type: DataTypes.UUID,    allowNull: false },
      latitude:              { type: DataTypes.FLOAT,   allowNull: true },
      longitude:             { type: DataTypes.FLOAT,   allowNull: true },
      is_default:            { type: DataTypes.BOOLEAN, defaultValue: false }
    }
  };

  for (const [table, columns] of Object.entries(migrations)) {
    try {
      const existing = await qi.describeTable(table);
      for (const [col, def] of Object.entries(columns)) {
        if (!existing[col]) {
          await qi.addColumn(table, col, def);
          console.log(`[MIGRATION] Added column ${table}.${col}`);
        }
      }
    } catch (e) {
      console.warn(`[MIGRATION] Skipped ${table}: ${e.message}`);
    }
  }
};

// Database synchronization
const syncDB = async () => {
  try {
    // safe sync: creates tables that don't exist, never drops
    await sequelize.sync();
    console.log('Database synced (safe sync).');

    // For SQLite: manually add any columns added to models after initial DB creation
    if ((process.env.DB_DIALECT || 'sqlite') === 'sqlite') {
      await runSQLiteMigrations();
    }

    await seedDB();
  } catch (error) {
    console.error('Database sync/seed failed:', error.message);
  }
};

const server = http.createServer(app);
// ── Startup Sequence ────────────────────────────────────────────────────────
const startServer = async () => {
  try {
    await syncDB();
    
    // Fixed path for scheduler
    const { initScheduler } = require('./services/scheduler');
    initScheduler();
    console.log('Scheduler initialized.');

    if (require.main === module) {
      server.listen(PORT, '0.0.0.0', () => {
        console.log(`Server is running on http://0.0.0.0:${PORT}`);
        logger.info(`Server started on port ${PORT} in ${isDev ? 'development' : 'production'} mode`);
      });
    }
  } catch (error) {
    console.error('Failed to start server:', error);
  }
};

startServer();

module.exports = app;

