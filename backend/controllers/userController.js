const { User, Task, TimeLog, Attendance } = require('../models');
const { Op } = require('sequelize');
const moment = require('moment');

// @desc    Get status of all employees (Managers/Admins)
// @route   GET /api/users/status
// @access  Private (Admin, Manager)
exports.getUsersStatus = async (req, res) => {
  try {
    const { Role } = require('../models');
    const users = await User.findAll({
      where: { 
        organizationId: req.organizationId 
      },
      attributes: ['id', 'name', 'phone'],
      include: [
        {
          model: Role,
          as: 'userRole',
          where: { name: 'EMPLOYEE' },
          attributes: []
        },
        {
          model: TimeLog,
          as: 'TimeLogs', // Sequelize default plural for TimeLog
          where: { endTime: null },
          required: false,
          include: [{ model: Task, attributes: ['id', 'title'] }]
        },
        {
          model: Attendance,
          as: 'Attendances', // Sequelize default plural for Attendance
          where: { date: moment().format('YYYY-MM-DD') },
          required: false
        }
      ]
    });

    const statusData = users.map(user => {
      const activeTimer = user.TimeLogs && user.TimeLogs.length > 0 ? user.TimeLogs[0] : null;
      const attendance = user.Attendances && user.Attendances.length > 0 ? user.Attendances[0] : null;

      return {
        id: user.id,
        name: user.name,
        phone: user.phone,
        isPunchedIn: !!attendance,
        isWorking: !!activeTimer,
        currentTask: activeTimer ? activeTimer.Task.title : null,
        startTime: activeTimer ? activeTimer.startTime : null
      };
    });

    res.status(200).json({
      success: true,
      data: statusData
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

exports.updateFcmToken = async (req, res) => {
  try {
    const { fcmToken } = req.body;
    const user = await User.findByPk(req.user.id);
    if (!user) return res.status(404).json({ success: false, message: 'User not found' });
    user.fcmToken = fcmToken;
    await user.save();
    res.status(200).json({ success: true, message: 'FCM Token updated' });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Update user profile
// @route   PUT /api/users/profile
// @access  Private
exports.updateProfile = async (req, res) => {
  try {
    const { name, email } = req.body;
    const user = await User.findByPk(req.user.id);
    
    if (name) user.name = name;
    if (email) user.email = email;
    
    await user.save();
    
    res.status(200).json({
      success: true,
      data: user
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Get all users (Admin/SuperAdmin)
// @route   GET /api/users
// @access  Private (Admin)
exports.getAllUsers = async (req, res) => {
  try {
    const { Role } = require('../models');
    // req.user.role doesn't exist on the model — read from the associated userRole loaded by protect middleware
    const roleName = req.user.userRole?.name || '';
    const isSuperAdmin = roleName.includes('ENTERPRISE_ADMIN') || roleName.includes('SUPER');
    const users = await User.findAll({
      where: isSuperAdmin ? {} : { organizationId: req.organizationId },
      include: [{ model: Role, as: 'userRole' }]
    });
    res.status(200).json({ success: true, data: users });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Create user manually (Admin)
// @route   POST /api/users
// @access  Private (Admin)
exports.createUser = async (req, res) => {
  try {
    const { name, phone, roleId, organizationId } = req.body;
    
    // Check if user already exists
    let user = await User.findOne({ where: { phone } });
    if (user) {
      return res.status(400).json({ success: false, message: 'User with this phone number already exists' });
    }

    user = await User.create({
      name,
      phone,
      roleId,
      organizationId: organizationId || req.organizationId
    });

    res.status(201).json({
      success: true,
      data: user
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Update user status (Active/Inactive)
// @route   PUT /api/users/:id/status
// @access  Private (Admin)
exports.updateStatus = async (req, res) => {
  try {
    const user = await User.findByPk(req.params.id);
    if (!user) return res.status(404).json({ success: false, message: 'User not found' });
    
    // Toggle active status
    user.isActive = !user.isActive;
    await user.save();

    res.status(200).json({ success: true, data: user, message: `User marked as ${user.isActive ? 'Active' : 'Inactive'}` });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Delete user
// @route   DELETE /api/users/:id
// @access  Private (Admin)
exports.deleteUser = async (req, res) => {
  try {
    const user = await User.findByPk(req.params.id);
    if (!user) return res.status(404).json({ success: false, message: 'User not found' });
    
    await user.destroy();
    res.status(200).json({ success: true, message: 'User permanently deleted' });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};
