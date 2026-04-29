const aiService = require('../services/aiService');
const { successResponse, errorResponse } = require('../utils/responseHandler');

// @desc    Parse task from natural language text
// @route   POST /api/v1/ai/parse-task
// @access  Private
exports.parseTask = async (req, res) => {
  try {
    const { prompt } = req.body;
    if (!prompt) {
      return errorResponse(res, 'Prompt is required', 400);
    }
    
    const parsedTask = await aiService.parseTaskFromText(prompt);
    return successResponse(res, parsedTask, 'Task parsed successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Generate daily report
// @route   POST /api/v1/ai/generate-report
// @access  Private
exports.generateReport = async (req, res) => {
  try {
    const { tasksCompleted, hoursLogged } = req.body;
    
    const reportText = await aiService.generateDailyReport(tasksCompleted || [], hoursLogged || 0);
    return successResponse(res, { reportText }, 'Report generated successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Get AI revenue forecast
// @route   GET /api/v1/ai/revenue-forecast
// @access  Private (Admin, Manager)
exports.getRevenueForecast = async (req, res) => {
  try {
    const { Invoice } = require('../models');
    const invoices = await Invoice.findAll({
      where: { organizationId: req.organizationId },
      limit: 20,
      order: [['createdAt', 'DESC']]
    });

    const forecast = await aiService.predictRevenue(invoices);
    return successResponse(res, { forecast }, 'Revenue forecast generated successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Get AI morning briefing
// @route   GET /api/v1/ai/daily-briefing
// @access  Private
exports.getDailyBriefing = async (req, res) => {
  try {
    const { Task, Habit } = require('../models');
    
    const tasks = await Task.findAll({
      where: { assigned_to: req.user.id, status: 'Not Started' },
      limit: 5
    });

    const habits = await Habit.findAll({
      where: { user_id: req.user.id },
      limit: 5
    });

    const briefing = await aiService.generateDailyBriefing(req.user.name, tasks, habits);
    return successResponse(res, { briefing }, 'Daily briefing generated');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Get AI team workload analysis
// @route   GET /api/v1/ai/workload-analysis
// @access  Private (Admin, Manager)
exports.getWorkloadAnalysis = async (req, res) => {
  try {
    const { Task, User } = require('../models');
    
    const teamData = await User.findAll({
      where: { organization_id: req.organizationId },
      attributes: ['id', 'name'],
      include: [{
        model: Task,
        as: 'assignedTasks',
        where: { status: 'Not Started' },
        required: false,
        attributes: ['id', 'title']
      }]
    });

    const analysis = await aiService.analyzeWorkload(teamData);
    return successResponse(res, { analysis }, 'Workload analysis generated');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Get AI-generated smart schedule
// @route   GET /api/v1/ai/smart-schedule
// @access  Private
exports.getSmartSchedule = async (req, res) => {
  try {
    const { Task } = require('../models');
    const tasks = await Task.findAll({
      where: { assigned_to: req.user.id, status: 'Not Started' },
      attributes: ['id', 'title', 'priority']
    });

    const schedule = await aiService.generateSmartSchedule(tasks);
    return successResponse(res, schedule, 'Smart schedule generated successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Get AI career growth plan
// @route   GET /api/v1/ai/growth-plan
// @access  Private
exports.getGrowthPlan = async (req, res) => {
  try {
    const { Task, Habit, TimeLog } = require('../models');
    
    // Aggregate some productivity stats for context
    const stats = {
      completedTasks: await Task.count({ where: { assigned_to: req.user.id, status: 'Completed' } }),
      habitStreak: await Habit.max('streak', { where: { user_id: req.user.id } }) || 0,
      totalHoursLogged: await TimeLog.sum('duration', { where: { user_id: req.user.id } }) || 0
    };

    const growthPlan = await aiService.generateGrowthPlan(req.user.name, stats);
    return successResponse(res, { growthPlan }, 'Growth plan generated successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Perform AI semantic search on tasks
// @route   POST /api/v1/ai/search
// @access  Private
exports.semanticSearch = async (req, res) => {
  try {
    const { query } = req.body;
    const { Task } = require('../models');
    
    const tasks = await Task.findAll({
      where: { organization_id: req.organizationId },
      attributes: ['id', 'title', 'description']
    });

    const results = await aiService.semanticSearchTasks(query, tasks);
    return successResponse(res, results, 'Search results generated');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Suggest best team member for delegation
// @route   POST /api/v1/ai/suggest-delegate
// @access  Private (Admin, Manager)
exports.suggestDelegate = async (req, res) => {
  try {
    const { taskTitle } = req.body;
    const { User, Task } = require('../models');
    
    const teamWorkload = await User.findAll({
      where: { organization_id: req.organizationId },
      attributes: ['id', 'name'],
      include: [{ model: Task, as: 'assignedTasks', where: { status: 'Not Started' }, required: false }]
    });

    const suggestion = await aiService.suggestDelegation(taskTitle, teamWorkload);
    return successResponse(res, suggestion, 'Delegation suggestion generated');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};
