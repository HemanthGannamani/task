const express = require('express');
const router = express.Router();
const { getAuditLogs } = require('../controllers/securityController');
const { protect, authorize } = require('../middleware/auth');

router.use(protect);
router.use(authorize('Admin', 'SuperAdmin'));

router.get('/audit-logs', getAuditLogs);

module.exports = router;
