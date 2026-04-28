const express = require('express');
const router = express.Router();
const AdminAuthController = require('../controllers/adminAuthController');
const { protect, checkPermission } = require('../middleware/auth');
const auditLogger = require('../middleware/auditLogger');

/**
 * Admin Authentication Routes (Public/MFA)
 */
router.post('/login', AdminAuthController.login);
router.post('/verify-mfa', AdminAuthController.verifyMFA);
router.post('/refresh-token', AdminAuthController.refreshToken);
router.post('/setup-mfa', protect, auditLogger('MFA_SETUP_INIT', 'User'), AdminAuthController.setupMFA);
router.post('/finalize-mfa', protect, auditLogger('MFA_ENABLED', 'User'), AdminAuthController.finalizeMFA);

const AdminController = require('../controllers/adminController');
const { broadcastNotification } = require('../controllers/notificationController');

/**
 * Admin Management Routes (Protected)
 */
router.get('/audit-logs', protect, checkPermission('view_audit_logs'), AdminController.getAuditLogs);
router.post('/notifications/send', protect, checkPermission('ALL'), broadcastNotification);

module.exports = router;
