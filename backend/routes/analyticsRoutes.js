const express = require('express');
const router = express.Router();
const {
  getMyAnalytics,
  getTeamAnalytics
} = require('../controllers/analyticsController');
const { protect, checkPermission } = require('../middleware/auth');

router.get('/me', protect, getMyAnalytics);
router.get('/team', protect, checkPermission('REPORT_VIEW'), getTeamAnalytics);

module.exports = router;
