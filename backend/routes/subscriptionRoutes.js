const express = require('express');
const router = express.Router();
const { getSubscriptionStatus, initiateSubscription, verifyAndUpgrade } = require('../controllers/subscriptionController');
const { protect } = require('../middleware/auth');

router.get('/status', protect, getSubscriptionStatus);
router.post('/initiate', protect, initiateSubscription);
router.post('/verify', protect, verifyAndUpgrade);

module.exports = router;

