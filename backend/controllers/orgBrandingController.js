const { Organization } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');

// @desc    Get organization branding settings
// @route   GET /api/v1/organizations/branding
// @access  Private
exports.getBranding = async (req, res) => {
  try {
    const org = await Organization.findByPk(req.organizationId, {
      attributes: ['id', 'name', 'primaryColor', 'brandSettings', 'logo']
    });
    if (!org) return errorResponse(res, 'Organization not found', 404);
    
    return successResponse(res, org, 'Branding retrieved successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Update organization branding settings
// @route   PUT /api/v1/organizations/branding
// @access  Private (Admin, Manager)
exports.updateBranding = async (req, res) => {
  try {
    const org = await Organization.findByPk(req.organizationId);
    if (!org) return errorResponse(res, 'Organization not found', 404);

    const { primaryColor, brandSettings, logo } = req.body;
    await org.update({ primaryColor, brandSettings, logo });
    
    return successResponse(res, org, 'Branding updated successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};
