const { TimeLog, Task } = require('../models');
const moment = require('moment');

// @desc    Start timer for a task
// @route   POST /api/time-logs/start
// @access  Private
exports.startTimeLog = async (req, res) => {
  try {
    const { taskId, description } = req.body;

    const task = await Task.findByPk(taskId);
    if (!task) {
      return res.status(404).json({ success: false, message: 'Task not found' });
    }

    // Check if there is already an active timer for this user
    const activeTimer = await TimeLog.findOne({
      where: {
        userId: req.user.id,
        endTime: null
      }
    });

    if (activeTimer) {
      // Auto-stop the active timer
      const endTime = new Date();
      const durationArr = moment.duration(moment(endTime).diff(moment(activeTimer.startTime)));
      const durationMinutes = Math.floor(durationArr.asMinutes());

      await activeTimer.update({
        endTime,
        duration: durationMinutes
      });
      console.log(`Auto-stopped active timer for User ${req.user.id}`);
    }

    const timeLog = await TimeLog.create({
      taskId,
      userId: req.user.id,
      startTime: new Date(),
      description
    });

    // Update task status to In Progress
    if (task.status === 'Not Started') {
      await task.update({ status: 'In Progress' });
    }

    res.status(201).json({
      success: true,
      data: timeLog
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Stop active timer
// @route   PUT /api/time-logs/stop
// @access  Private
exports.stopTimeLog = async (req, res) => {
  try {
    const timeLog = await TimeLog.findOne({
      where: {
        userId: req.user.id,
        endTime: null
      }
    });

    if (!timeLog) {
      return res.status(404).json({ success: false, message: 'No active timer found' });
    }

    const endTime = new Date();
    const durationArr = moment.duration(moment(endTime).diff(moment(timeLog.startTime)));
    const durationMinutes = Math.floor(durationArr.asMinutes());

    await timeLog.update({
      endTime,
      duration: durationMinutes
    });

    res.status(200).json({
      success: true,
      data: timeLog
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Get logs for a task
// @route   GET /api/time-logs/task/:taskId
// @access  Private
exports.getTaskLogs = async (req, res) => {
  try {
    const logs = await TimeLog.findAll({
      where: { taskId: req.params.taskId },
      order: [['start_time', 'DESC']]
    });

    res.status(200).json({
      success: true,
      data: logs
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Get active timer for current user
// @route   GET /api/time-logs/active
// @access  Private
exports.getActiveTimer = async (req, res) => {
  try {
    const activeTimer = await TimeLog.findOne({
      where: {
        userId: req.user.id,
        endTime: null
      },
      include: [{ model: Task, attributes: ['id', 'title'] }]
    });

    res.status(200).json({
      success: true,
      data: activeTimer
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};
