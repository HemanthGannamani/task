const { User } = require('../models');

// @desc    Update user's live location
// @route   PUT /api/users/location
// @access  Private
exports.updateLocation = async (req, res) => {
  try {
    const { latitude, longitude } = req.body;

    if (latitude === undefined || longitude === undefined) {
      return res.status(400).json({ success: false, message: 'Please provide coordinates' });
    }

    await User.update({
      lastLatitude: latitude,
      lastLongitude: longitude,
      lastLocationUpdate: new Date()
    }, {
      where: { id: req.user.id }
    });

    res.status(200).json({
      success: true,
      message: 'Location updated'
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Get team live locations (for Managers/Admins)
// @route   GET /api/users/team-locations
// @access  Private
exports.getTeamLocations = async (req, res) => {
  try {
    const users = await User.findAll({
      where: { 
        organizationId: req.user.organizationId,
        isActive: true
      },
      attributes: ['id', 'name', 'lastLatitude', 'lastLongitude', 'lastLocationUpdate']
    });

    // Filter out users who haven't updated location for a long time if needed
    res.status(200).json({
      success: true,
      data: users
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};
