const express = require('express');
const router = express.Router();
const { getEngagementStats, awardPoints, getLeaderboard } = require('../controllers/engagementController');
const { protect } = require('../middleware/auth');

router.get('/stats', protect, getEngagementStats);
router.get('/leaderboard', protect, getLeaderboard);
router.post('/points', protect, awardPoints);

module.exports = router;
