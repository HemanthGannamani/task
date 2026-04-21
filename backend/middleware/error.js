const Sentry = require('../config/sentry');

const errorHandler = (err, req, res, next) => {
  let error = { ...err };
  error.message = err.message;

  // Log to console for dev
  console.error(err);

  // Send to Sentry for production
  if (process.env.NODE_ENV === 'production' && Sentry) {
    Sentry.captureException(err);
  }

  // Mongoose/Sequelize specific errors (customizable)
  if (err.name === 'SequelizeUniqueConstraintError') {
    const message = 'Duplicate field value entered';
    return res.status(400).json({ success: false, message });
  }

  res.status(error.statusCode || 500).json({
    success: false,
    message: error.message || 'Server Error'
  });
};

module.exports = errorHandler;
