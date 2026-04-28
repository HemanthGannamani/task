const express = require('express');
const router = express.Router();
const { getEngagementStats, awardPoints, getLeaderboard, evaluateBadges } = require('../controllers/engagementController');
const { protect } = require('../middleware/auth');

router.get('/stats', protect, getEngagementStats);
router.get('/leaderboard', protect, getLeaderboard);
router.post('/points', protect, awardPoints);
router.post('/badges/evaluate', protect, evaluateBadges);

module.exports = router;
