const auditLogService = require('../services/auditLogService');

/**
 * Middleware to log sensitive administrative actions
 * @param {string} action - The action being performed (e.g., 'UPDATE_ROLE')
 * @param {string} entityType - The type of entity (e.g., 'User')
 * @returns {Function} Middleware function
 */
const auditLogger = (action, entityType) => {
  return async (req, res, next) => {
    // We wrap res.send to only log if the request was successful
    const originalSend = res.send;
    
    res.send = function (data) {
      if (res.statusCode >= 200 && res.statusCode < 300) {
        // Log the action asynchronously
        auditLogService.logAction({
          adminId: req.user ? req.user.id : null,
          action,
          entityType,
          entityId: req.params.id || req.body.id || null,
          metadata: {
            method: req.method,
            url: req.originalUrl,
            status: res.statusCode,
            // You can add more context here if needed, but be careful with sensitive data
            severity: action.includes('DELETE') || action.includes('ROLE') ? 'CRITICAL' : 'INFO'
          },
          req
        }).catch(err => console.error('Audit Logging Failed:', err));
      }
      return originalSend.apply(res, arguments);
    };
    
    next();
  };
};

module.exports = auditLogger;
