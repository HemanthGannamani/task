const { User, Engagement, ActivityLog } = require('../models');

const getEngagementStats = async (req, res) => {
  try {
    const user = await User.findByPk(req.user.id, {
      attributes: ['currentStreak', 'totalPoints', 'languagePreference', 'subscriptionPlan']
    });

    const badges = await Engagement.findAll({
      where: { user_id: req.user.id, type: 'Badge' }
    });

    res.status(200).json({
      success: true,
      data: {
        stats: user,
        badges
      }
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

const awardPoints = async (req, res) => {
  try {
    const { points, reason } = req.body;
    const user = await User.findByPk(req.user.id);
    
    user.totalPoints += points;
    await user.save();

    await Engagement.create({
      user_id: user.id,
      type: 'Point',
      name: reason || 'Earned points',
      description: `User earned ${points} points.`
    });

    await ActivityLog.create({
      user_id: user.id,
      action: 'POINTS_EARNED',
      details: `Earned ${points} points for ${reason}`
    });

    res.status(200).json({
      success: true,
      message: `${points} points awarded successfully.`,
      totalPoints: user.totalPoints
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

const getLeaderboard = async (req, res) => {
  try {
    const leaderboard = await User.findAll({
      where: { organizationId: req.user.organizationId },
      attributes: ['id', 'name', 'totalPoints', 'currentStreak'],
      order: [['totalPoints', 'DESC']],
      limit: 10
    });

    res.status(200).json({
      success: true,
      data: leaderboard
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

module.exports = {
  getEngagementStats,
  awardPoints,
  getLeaderboard
};
