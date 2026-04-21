const { Organization, User } = require('../models');

// @desc    Get all organizations (Super Admin only)
// @route   GET /api/organizations
// @access  Private/Admin
exports.getOrganizations = async (req, res) => {
  try {
    // If not super admin, they might only see their own org
    // For now, listing all for the Admin Dashboard
    const organizations = await Organization.findAll({
      include: [{ model: User, attributes: ['id', 'name', 'phone'] }]
    });

    res.status(200).json({
      success: true,
      data: organizations
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Create organization (Super Admin)
// @route   POST /api/organizations
// @access  Private/Admin
exports.createOrganization = async (req, res) => {
  try {
    const { name, ownerId } = req.body;
    
    // Check if duplicate name
    let org = await Organization.findOne({ where: { name } });
    if (org) return res.status(400).json({ success: false, message: 'Organization name already exists' });

    org = await Organization.create({
      name,
      ownerId: ownerId || null,
      slug: name.toLowerCase().replace(/ /g, '-')
    });

    res.status(201).json({
      success: true,
      data: org
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Delete organization
// @route   DELETE /api/organizations/:id
exports.deleteOrganization = async (req, res) => {
  try {
    const org = await Organization.findByPk(req.params.id);
    if (!org) return res.status(404).json({ success: false, message: 'Organization not found' });
    await org.destroy();
    res.status(200).json({ success: true, message: 'Organization deleted' });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};
