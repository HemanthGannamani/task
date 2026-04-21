const { Role, Permission, RolePermission, User } = require('../models');

// @desc    Assign Role to User
// @route   PUT /api/permissions/assign-role
// @access  Private (Admin)
exports.assignRole = async (req, res) => {
  try {
    const { userId, roleId } = req.body;
    
    const user = await User.findByPk(userId);
    if (!user) return res.status(404).json({ success: false, message: 'User not found' });
    
    // Safety check for multi-tenancy
    if (user.organizationId !== req.organizationId) {
      return res.status(403).json({ success: false, message: 'Unauthorized' });
    }

    user.roleId = roleId;
    await user.save();

    res.status(200).json({ success: true, message: 'Role assigned successfully' });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Create Custom Role
exports.createRole = async (req, res) => {
  try {
    const { name, permissions } = req.body; // permissions is array of permission names

    const role = await Role.create({
      name,
      organizationId: req.organizationId
    });

    if (permissions && permissions.length > 0) {
      const dbPermissions = await Permission.findAll({ where: { name: permissions } });
      await role.addPermissions(dbPermissions);
    }

    res.status(201).json({ success: true, data: role });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get all permissions
exports.getPermissions = async (req, res) => {
  try {
    const permissions = await Permission.findAll();
    res.status(200).json({ success: true, data: permissions });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get all roles
// @route   GET /api/permissions/roles
exports.getRoles = async (req, res) => {
  try {
    const roles = await Role.findAll();
    res.status(200).json({ success: true, data: roles });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};
