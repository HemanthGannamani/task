const AuditService = require('../services/AuditService');

const logActivity = (action, entityType, severity = 'INFO') => {
  return async (req, res, next) => {
    // Only log if request was successful
    res.on('finish', async () => {
      if (res.statusCode >= 200 && res.statusCode < 300) {
        try {
          await AuditService.logAction({
            adminId: req.user ? req.user.id : null,
            action,
            entityType,
            entityId: req.params.id || req.body.id || null,
            metadata: {
              body: req.method === 'POST' || req.method === 'PUT' ? req.body : undefined,
              query: req.query
            },
            severity
          }, req);
        } catch (error) {
          console.error('Activity Log Error:', error);
        }
      }
    });
    next();
  };
};

module.exports = logActivity;
