const { AuditLog, User } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');
const { maskData, decrypt } = require('../utils/encryption');

/**
 * High-level Administrative Controller
 */
class AdminController {
  /**
   * Fetch system audit logs with filtering and pagination
   */
  static async getAuditLogs(req, res) {
    const { page = 1, limit = 20, adminId, action, severity } = req.query;
    const offset = (page - 1) * limit;

    const where = {};
    if (adminId) where.adminId = adminId;
    if (action) where.action = action;
    if (severity) where.severity = severity;

    try {
      const { count, rows } = await AuditLog.findAndCountAll({
        where,
        limit: parseInt(limit),
        offset: parseInt(offset),
        order: [['created_at', 'DESC']],
        include: [{ model: User, as: 'admin', attributes: ['name', 'email'] }]
      });

      // Decrypt/Mask admin emails in the logs
      const logs = rows.map(log => {
        const logData = log.toJSON();
        if (logData.admin && logData.admin.email) {
          logData.admin.email = maskData(decrypt(logData.admin.email), 'email');
        }
        return logData;
      });

      return successResponse(res, {
        total: count,
        pages: Math.ceil(count / limit),
        currentPage: parseInt(page),
        logs
      });
    } catch (error) {
      return errorResponse(res, `Failed to fetch logs: ${error.message}`);
    }
  }

  /**
   * Additional admin controls (e.g., mass role update) can go here
   */
}

module.exports = AdminController;
