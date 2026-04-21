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
      efficiency: isFreePlan ? undefined : (completionRate * 0.8 - (delayedTasks * 5)).toFixed(1), // Mock efficiency formula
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
