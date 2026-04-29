const { Task, TimeLog, User, Report } = require('../models');
const { Op } = require('sequelize');
const sequelize = require('../config/database');
const moment = require('moment');

// @desc    Get employee analytics (self)
// @route   GET /api/analytics/me
// @access  Private
exports.getMyAnalytics = async (req, res) => {
  try {
    const userId = req.user.id;

    // 1. Task stats
    const totalTasks = await Task.count({ where: { assignedTo: userId } });
    const completedTasks = await Task.count({ where: { assignedTo: userId, status: 'Completed' } });
    const delayedTasks = await Task.count({ 
      where: { 
        assignedTo: userId, 
        status: { [Op.ne]: 'Completed' },
        dueDate: { [Op.lt]: new Date() }
      } 
    });

    // 2. Time tracking stats (this week)
    const weekStart = moment().startOf('week').toDate();
    const totalDuration = await TimeLog.sum('duration', {
      where: {
        userId,
        startTime: { [Op.gte]: weekStart }
      }
    }) || 0;

    // 3. Efficiency calculation
    const completionRate = totalTasks > 0 ? (completedTasks / totalTasks * 100).toFixed(1) : 0;
    
    // 4. Engagement (Streaks & Badges)
    const user = await User.findByPk(userId, { attributes: ['currentStreak', 'totalPoints', 'subscriptionPlan'] });
    
    const isFreePlan = user.subscriptionPlan === 'Free';
    
    const responseData = {
      tasks: { 
        total: totalTasks, 
        completed: completedTasks,
        delayed: delayedTasks,
        completionRate: isFreePlan ? undefined : completionRate
      },
      time: isFreePlan ? undefined : { totalMinutes: totalDuration, totalHours: (totalDuration / 60).toFixed(2) },
      efficiency: isFreePlan ? undefined : Math.max(0, completionRate - (delayedTasks * 2)).toFixed(1), // Updated efficiency logic
      engagement: {
        streak: user.currentStreak,
        points: user.totalPoints,
        badges: isFreePlan ? undefined : ['Task Master', 'Consistency Specialist']
      },
      isLimited: isFreePlan
    };

    res.status(200).json({
      success: true,
      data: responseData
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Get team analytics (Manager/Admin)
// @route   GET /api/analytics/team
// @access  Private (Admin, Manager)
exports.getTeamAnalytics = async (req, res) => {
  try {
    const { Role } = require('../models');
    const users = await User.findAll({
      where: { 
        organizationId: req.user.organizationId,
      },
      attributes: ['id', 'name', 'phone'],
      include: [
        {
          model: Role,
          as: 'userRole',
          where: {
            name: { [Op.ne]: 'SYSTEM_ADMIN' }
          },
          attributes: []
        },
        { 
          model: Task, 
          as: 'assignedTasks', 
          attributes: ['id', 'status', 'dueDate', 'createdAt', 'updatedAt'] 
        }
      ]
    });

    const teamData = await Promise.all(users.map(async user => {
      const tasks = user.assignedTasks || [];
      const completed = tasks.filter(t => t.status === 'Completed');
      const delayed = tasks.filter(t => t.status !== 'Completed' && t.dueDate && moment(t.dueDate).isBefore(moment()));
      
      const todayLogs = await TimeLog.findAll({
        where: { 
          userId: user.id, 
          startTime: { [Op.gte]: moment().startOf('day').toDate() } 
        }
      });
      
      const todayMinutes = todayLogs.reduce((acc, log) => acc + (log.duration || 0), 0);
      const isOnline = await TimeLog.findOne({ where: { userId: user.id, endTime: null } });

      // Calculate Productivity Score (Simplified)
      let score = 0;
      if (tasks.length > 0) {
        score = (completed.length / tasks.length) * 100 - (delayed.length * 10);
      }

      return {
        id: user.id,
        name: user.name,
        phone: user.phone,
        activeTasks: tasks.filter(t => t.status === 'In Progress' || t.status === 'Open').length,
        completedTasks: completed.length,
        delayedTasks: delayed.length,
        todayHours: (todayMinutes / 60).toFixed(2),
        productivityScore: Math.max(0, score).toFixed(0),
        status: isOnline ? 'Online' : 'Offline'
      };
    }));

    res.status(200).json({
      success: true,
      data: teamData
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Get Manager Summary
// @route   GET /api/analytics/manager/summary
// @access  Private (Manager)
exports.getManagerSummary = async (req, res) => {
  try {
    const { Role } = require('../models');
    const users = await User.findAll({
      where: { organizationId: req.user.organizationId }
    });

    const activeUsersCount = await TimeLog.count({
      where: { endTime: null },
      distinct: true,
      col: 'userId'
    });

    const pendingTasks = await Task.count({
      where: { status: { [Op.in]: ['Open', 'In Progress'] } }
    });

    const teamStatus = await Promise.all(users.map(async user => {
      const isOnline = await TimeLog.findOne({ where: { userId: user.id, endTime: null }, include: [{ model: Task }] });
      return {
        name: user.name,
        currentTask: isOnline && isOnline.Task ? isOnline.Task.title : '',
        isWorking: !!isOnline,
        productivityScore: 0 // Fetch actual score similarly if needed
      };
    }));

    res.status(200).json({
      success: true,
      data: {
        activeUsers: activeUsersCount,
        pendingTasks,
        teamStatus
      }
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Get Admin Summary
// @route   GET /api/analytics/admin/summary
// @access  Private (Admin)
exports.getAdminSummary = async (req, res) => {
  try {
    const { Subscription } = require('../models');
    const totalUsers = await User.count({ where: { organizationId: req.user.organizationId } });
    
    // In multi-tenant, active subscriptions might be globally tracked or per org
    const activeSubscriptions = await Subscription.count({ where: { status: 'active', organizationId: req.user.organizationId } });
    
    const tasksToday = await Task.count({
      where: {
        organizationId: req.user.organizationId,
        createdAt: { [Op.gte]: moment().startOf('day').toDate() }
      }
    });

    // Replace mock formula with actual completion rate of all tasks in org
    const totalOrgTasks = await Task.count({ where: { organizationId: req.user.organizationId } });
    const completedOrgTasks = await Task.count({ where: { organizationId: req.user.organizationId, status: 'Completed' } });
    const globalEfficiency = totalOrgTasks > 0 ? (completedOrgTasks / totalOrgTasks * 100).toFixed(1) : 0.0;

    // Fetch recent audits or logs
    const AuditService = require('../services/AuditService'); // Make sure Audit is available, or use Report model
    const { AuditLog } = require('../models');
    const recentActivity = await AuditLog.findAll({
      where: { organizationId: req.user.organizationId },
      limit: 5,
      order: [['createdAt', 'DESC']],
      attributes: ['action', 'createdAt']
    });

    res.status(200).json({
      success: true,
      data: {
        totalUsers,
        activeSubscriptions,
        tasksToday,
        globalEfficiency: parseFloat(globalEfficiency),
        recentActivity
      }
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Get Team Capacity Matrix
// @route   GET /api/analytics/capacity
// @access  Private (Manager/Admin)
exports.getCapacityMatrix = async (req, res) => {
  try {
    const { Role } = require('../models');
    
    // Get all users in the org
    const users = await User.findAll({
      where: { organizationId: req.user.organizationId },
      attributes: ['id', 'name', 'phone'],
      include: [
        {
          model: Role,
          as: 'userRole',
          where: { name: { [Op.ne]: 'SYSTEM_ADMIN' } },
          attributes: []
        },
        { 
          model: Task, 
          as: 'assignedTasks', 
          where: { status: { [Op.in]: ['Open', 'In Progress'] } },
          required: false,
          attributes: ['id', 'status', 'estimatedTime'] // Assuming estimatedTime exists
        }
      ]
    });

    const capacityData = users.map(user => {
      // Calculate total estimated hours (fallback to 2 hours per task if not defined)
      const totalHours = user.assignedTasks.reduce((sum, task) => {
        const est = task.estimatedTime ? parseFloat(task.estimatedTime) : 2.0;
        return sum + est;
      }, 0);

      // Status: Red (>40h), Yellow (30-40h), Green (<30h)
      let status = 'Green';
      if (totalHours > 40) status = 'Red';
      else if (totalHours >= 30) status = 'Yellow';

      return {
        id: user.id,
        name: user.name,
        assignedTasksCount: user.assignedTasks.length,
        totalEstimatedHours: totalHours,
        capacityStatus: status
      };
    });

    // Sort by most loaded first
    capacityData.sort((a, b) => b.totalEstimatedHours - a.totalEstimatedHours);

    res.status(200).json({
      success: true,
      data: capacityData
    });

  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};
