const { User, TimeLog, Report, Task, Comment } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');

// @desc    Request account and data deletion (Soft Delete / Anonymization for compliance)
// @route   POST /api/compliance/request-deletion
// @access  Private
exports.requestAccountDeletion = async (req, res) => {
  try {
    const userId = req.user.id;
    const user = await User.findByPk(userId);

    if (!user) {
      return errorResponse(res, 'User not found', 404);
    }

    // Instead of HARD DELETE, we anonymize user data to maintain organizational analytics integrity
    // PII (Personally Identifiable Information) is wiped.
    const anonymizedName = `Deleted_User_${userId}`;
    const anonymizedEmail = `deleted_${userId}@anonymized.local`;
    const anonymizedPhone = `+0000000000${userId}`;

    await user.update({
      name: anonymizedName,
      email: anonymizedEmail,
      emailHash: anonymizedEmail,
      phone: anonymizedPhone,
      phoneHash: anonymizedPhone,
      isActive: false, // Mark account as inactive
      fcmToken: null
    });

    // We keep TimeLogs, Reports, and Tasks as they belong to the organization,
    // but they are now tied to an anonymized user profile.

    return successResponse(res, null, 'Account successfully anonymized and deactivated in compliance with data privacy standards.');
  } catch (error) {
    return errorResponse(res, error.message, 500);
  }
};
