const { Workspace, Organization } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');

// @desc    Get all workspaces for an organization
// @route   GET /api/workspaces
// @access  Private
exports.getWorkspaces = async (req, res) => {
  try {
    const { organizationId } = req.query;
    
    const whereClause = {};
    if (organizationId) {
      whereClause.organizationId = organizationId;
    } else if (req.user && req.user.organizationId) {
      // Default to user's organization if not specified
      whereClause.organizationId = req.user.organizationId;
    }

    const workspaces = await Workspace.findAll({
      where: whereClause,
      include: [{ model: Organization, attributes: ['name'] }]
    });

    return successResponse(res, workspaces);
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Create a new workspace
// @route   POST /api/workspaces
// @access  Private/Admin
exports.createWorkspace = async (req, res) => {
  try {
    const { name, organizationId, latitude, longitude, isDefault } = req.body;
    
    const orgId = organizationId || (req.user ? req.user.organizationId : null);
    
    if (!orgId) {
      return errorResponse(res, 'Organization ID is required', 400);
    }

    // If setting as default, unset other defaults for this org
    if (isDefault) {
      await Workspace.update({ isDefault: false }, { where: { organizationId: orgId } });
    }

    const workspace = await Workspace.create({
      name,
      organizationId: orgId,
      latitude,
      longitude,
      isDefault: !!isDefault
    });

    return successResponse(res, workspace, 'Workspace created successfully', 201);
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Delete a workspace
// @route   DELETE /api/workspaces/:id
// @access  Private/Admin
exports.deleteWorkspace = async (req, res) => {
  try {
    const workspace = await Workspace.findByPk(req.params.id);
    if (!workspace) return errorResponse(res, 'Workspace not found', 404);
    
    await workspace.destroy();
    return successResponse(res, null, 'Workspace deleted successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};
