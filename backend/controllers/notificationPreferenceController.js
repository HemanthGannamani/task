const { NotificationPreference } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');

// @desc    Get user notification preferences
// @route   GET /api/v1/notification-preferences
// @access  Private
exports.getPreferences = async (req, res) => {
  try {
    let [preferences] = await NotificationPreference.findOrCreate({
      where: { userId: req.user.id },
      defaults: { userId: req.user.id }
    });
    return successResponse(res, preferences, 'Preferences retrieved successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Update user notification preferences
// @route   PUT /api/v1/notification-preferences
// @access  Private
exports.updatePreferences = async (req, res) => {
  try {
    const preferences = await NotificationPreference.findOne({ where: { userId: req.user.id } });
    if (!preferences) return errorResponse(res, 'Preferences not found', 404);

    await preferences.update(req.body);
    return successResponse(res, preferences, 'Preferences updated successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};
