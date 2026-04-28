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

const evaluateBadges = async (req, res) => {
  try {
    const user = await User.findByPk(req.user.id);
    if (!user) return res.status(404).json({ success: false, message: 'User not found' });

    const newBadges = [];
    const existingBadges = await Engagement.findAll({
      where: { user_id: req.user.id, type: 'Badge' }
    });
    const existingNames = existingBadges.map(b => b.name);

    // Rule 1: Point Milestone
    if (user.totalPoints >= 100 && !existingNames.includes('Centurion')) {
      await Engagement.create({ user_id: user.id, organizationId: req.user.organizationId, type: 'Badge', name: 'Centurion', description: 'Earned 100 total points!' });
      newBadges.push('Centurion');
    }

    // Rule 2: Night Owl (just an example based on current hour)
    const currentHour = new Date().getHours();
    if ((currentHour >= 22 || currentHour <= 4) && !existingNames.includes('Night Owl')) {
      await Engagement.create({ user_id: user.id, organizationId: req.user.organizationId, type: 'Badge', name: 'Night Owl', description: 'Completed tasks late at night.' });
      newBadges.push('Night Owl');
    }

    res.status(200).json({
      success: true,
      newBadges,
      message: newBadges.length > 0 ? `Unlocked badges: ${newBadges.join(', ')}` : 'No new badges unlocked.'
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

module.exports = {
  getEngagementStats,
  awardPoints,
  getLeaderboard,
  evaluateBadges
};
