const { Organization } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');
const axios = require('axios');

// @desc    Get organization integrations
// @route   GET /api/v1/integrations
// @access  Private
exports.getIntegrations = async (req, res) => {
  try {
    const org = await Organization.findByPk(req.organizationId);
    if (!org) return errorResponse(res, 'Organization not found', 404);

    const integrations = org.settings?.integrations || {};
    
    return successResponse(res, integrations, 'Integrations retrieved successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Save integration settings
// @route   POST /api/v1/integrations
// @access  Private (Admin only)
exports.saveIntegration = async (req, res) => {
  try {
    const { provider, webhookUrl, enabled } = req.body;
    
    if (!provider) {
      return errorResponse(res, 'Provider is required', 400);
    }

    const org = await Organization.findByPk(req.organizationId);
    if (!org) return errorResponse(res, 'Organization not found', 404);

    // Ensure Organization is Premium or Business
    if (org.subscriptionPlan === 'Free') {
      return errorResponse(res, 'Premium or Business plan required for integrations', 403);
    }

    const settings = org.settings || {};
    settings.integrations = settings.integrations || {};
    
    settings.integrations[provider] = {
      webhookUrl: webhookUrl || '',
      enabled: enabled !== undefined ? enabled : true,
      updatedAt: new Date().toISOString()
    };

    // Update settings
    await Organization.update(
      { settings },
      { where: { id: req.organizationId } }
    );

    return successResponse(res, settings.integrations[provider], 'Integration saved successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Trigger a test webhook
// @route   POST /api/v1/integrations/test
// @access  Private
exports.testWebhook = async (req, res) => {
  try {
    const { provider } = req.body;
    const org = await Organization.findByPk(req.organizationId);
    
    const integration = org?.settings?.integrations?.[provider];
    if (!integration || !integration.enabled || !integration.webhookUrl) {
      return errorResponse(res, `No active webhook configured for ${provider}`, 400);
    }

    // Call webhook
    try {
      await axios.post(integration.webhookUrl, {
        text: `🚀 Test message from Task Management App for ${org.name}! Your integration is working perfectly.`
      });
      return successResponse(res, {}, 'Test payload sent successfully');
    } catch (webhookError) {
      return errorResponse(res, `Failed to reach webhook: ${webhookError.message}`, 400);
    }

  } catch (error) {
    return errorResponse(res, error.message);
  }
};
