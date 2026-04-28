const { AuditLog, User } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');

// @desc    Get audit logs for the organization
// @route   GET /api/v1/security/audit-logs
// @access  Private (Admin)
exports.getAuditLogs = async (req, res) => {
  try {
    const logs = await AuditLog.findAll({
      where: { organizationId: req.organizationId },
      include: [{ model: User, attributes: ['name', 'email'] }],
      order: [['createdAt', 'DESC']],
      limit: 100
    });
    return successResponse(res, logs, 'Audit logs retrieved successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};
