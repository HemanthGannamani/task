const { AuditLog } = require('../models');
const logger = require('../config/logger');

/**
 * Enterprise Audit Logging Service
 * Handles record keeping for administrative actions
 */
class AuditLogService {
  /**
   * Log an administrative action
   * @param {Object} data Audit log details
   */
  async logAction({ userId, action, entityType, entityId, metadata, req }) {
    try {
      const log = await AuditLog.create({
        userId,
        action,
        entityType,
        entityId,
        organizationId: req ? req.organizationId : (metadata ? metadata.organizationId : null),
        metadata,
        ipAddress: req ? req.ip : null,
        userAgent: req ? req.headers['user-agent'] : null,
        severity: metadata && metadata.severity ? metadata.severity : 'INFO'
      });
      
      // If critical, also log to Winston for immediate observability
      if (log.severity === 'CRITICAL') {
        logger.warn(`CRITICAL AUDIT: ${action} by Admin ${adminId} on ${entityType}:${entityId}`);
      }

      return log;
    } catch (error) {
      logger.error(`Audit Log Error: ${error.message}`);
      // Fail silently to prevent interrupting business logic, but log to Winston
    }
  }

  /**
   * Clean up old logs (e.g., > 90 days)
   * This would typically be called by a BullMQ worker
   */
  async pruneOldLogs(days = 90) {
    // Implementation for retention policy
    logger.info(`Pruning audit logs older than ${days} days...`);
  }
}

module.exports = new AuditLogService();
