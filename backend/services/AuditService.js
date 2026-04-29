const { AuditLog } = require('../models');

class AuditService {
  /**
   * Log a security or administrative action
   * @param {Object} params
   * @param {string} params.adminId - The UUID of the admin performing the action
   * @param {string} params.action - Action constant (e.g., 'USER_DELETED')
   * @param {string} params.entityType - Model name (e.g., 'User')
   * @param {string} [params.entityId] - ID of the affected entity
   * @param {Object} [params.metadata] - Extra context (old values, changes)
   * @param {string} [params.severity] - INFO, WARNING, CRITICAL
   * @param {Object} req - The Express request object to extract IP/UA
   */
  static async logAction({ userId, action, entityType, entityId, metadata, severity = 'INFO' }, req = null) {
    try {
      const ipAddress = req ? (req.headers['x-forwarded-for'] || req.socket.remoteAddress) : 'SYSTEM';
      const userAgent = req ? req.headers['user-agent'] : 'SYSTEM';

      const log = await AuditLog.create({
        userId,
        action,
        entityType,
        entityId,
        organizationId: req ? req.organizationId : (metadata ? metadata.organizationId : null),
        metadata: {
          ...metadata,
          path: req ? req.originalUrl : undefined,
          method: req ? req.method : undefined
        },
        ipAddress,
        userAgent,
        severity
      });

      // If critical, we should trigger an alert (to be implemented in alertService)
      if (severity === 'CRITICAL') {
        console.warn(`[AUDIT-CRITICAL] ${action} performed by ${adminId}`);
        // TODO: Call AlertService.notifyAdmins(...)
      }

      return log;
    } catch (error) {
      console.error('Audit Logging Failed:', error);
      // We don't throw here to avoid breaking the main request flow, 
      // but in a real production app we might queue this.
    }
  }
}

module.exports = AuditService;
