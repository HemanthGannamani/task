const express = require('express');
const router = express.Router();
const {
  getMyAnalytics,
  getTeamAnalytics,
  getManagerSummary,
  getAdminSummary,
  getCapacityMatrix
} = require('../controllers/analyticsController');
const { protect, checkPermission, checkPlan } = require('../middleware/auth');

router.get('/me', protect, getMyAnalytics);
router.get('/team', protect, checkPermission('REPORT_VIEW'), getTeamAnalytics);
router.get('/manager/summary', protect, getManagerSummary);
router.get('/admin/summary', protect, getAdminSummary);
router.get('/capacity', protect, checkPlan('Premium'), getCapacityMatrix);

module.exports = router;
