const express = require('express');
const router = express.Router();
const { getRewards, redeemReward } = require('../controllers/rewardController');
const { protect } = require('../middleware/auth');

router.use(protect);

router.get('/', getRewards);
router.post('/:id/redeem', redeemReward);

module.exports = router;
