const { Reward, UserReward, User, Engagement } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');

// @desc    Get all available rewards
// @route   GET /api/v1/rewards
// @access  Private
exports.getRewards = async (req, res) => {
  try {
    const rewards = await Reward.findAll({ where: { isAvailable: true } });
    return successResponse(res, rewards, 'Rewards retrieved successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Redeem a reward
// @route   POST /api/v1/rewards/:id/redeem
// @access  Private
exports.redeemReward = async (req, res) => {
  try {
    const reward = await Reward.findByPk(req.params.id);
    if (!reward) return errorResponse(res, 'Reward not found', 404);

    // Check user points
    const engagement = await Engagement.findOne({ where: { userId: req.user.id } });
    const userPoints = engagement ? engagement.totalPoints : 0;

    if (userPoints < reward.cost) {
      return errorResponse(res, 'Insufficient points', 400);
    }

    // Deduct points (simplified)
    await engagement.update({ totalPoints: userPoints - reward.cost });

    // Record redemption
    await UserReward.create({
      userId: req.user.id,
      rewardId: reward.id
    });

    return successResponse(res, null, `Successfully redeemed ${reward.name}!`);
  } catch (error) {
    return errorResponse(res, error.message);
  }
};
