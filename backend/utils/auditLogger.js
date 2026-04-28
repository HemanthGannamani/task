const { AuditLog } = require('../models');

const logAction = async ({ action, entityType, entityId, userId, organizationId, details, req }) => {
  try {
    await AuditLog.create({
      action,
      entityType,
      entityId,
      userId,
      organizationId,
      details,
      ipAddress: req ? req.ip || req.connection.remoteAddress : null
    });
  } catch (error) {
    console.error('[AuditLog] Failed to log action:', error);
  }
};

module.exports = { logAction };
