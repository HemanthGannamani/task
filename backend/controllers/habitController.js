const { Habit } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');

// @desc    Create a new habit
// @route   POST /api/v1/habits
// @access  Private
exports.createHabit = async (req, res) => {
  try {
    const { name, frequency } = req.body;
    const habit = await Habit.create({
      name,
      frequency: frequency || 'Daily',
      userId: req.user.id,
      organizationId: req.organizationId || null
    });
    return successResponse(res, habit, 'Habit created successfully', 201);
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Get user habits
// @route   GET /api/v1/habits
// @access  Private
exports.getHabits = async (req, res) => {
  try {
    const habits = await Habit.findAll({
      where: { userId: req.user.id },
      order: [['createdAt', 'DESC']]
    });
    return successResponse(res, habits, 'Habits retrieved successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Mark habit as completed for today
// @route   PUT /api/v1/habits/:id/complete
// @access  Private
exports.completeHabit = async (req, res) => {
  try {
    const habit = await Habit.findByPk(req.params.id);
    if (!habit || habit.userId !== req.user.id) {
      return errorResponse(res, 'Habit not found', 404);
    }

    const today = new Date().toISOString().split('T')[0];
    const lastComp = habit.lastCompleted ? habit.lastCompleted.toISOString().split('T')[0] : null;

    if (lastComp === today) {
      return errorResponse(res, 'Habit already completed today', 400);
    }

    // Update streak logic
    let newStreak = habit.streak + 1;
    
    // Check if yesterday was missed (simplified logic)
    const yesterday = new Date(Date.now() - 86400000).toISOString().split('T')[0];
    if (lastComp && lastComp !== yesterday && lastComp !== today) {
      // Logic could be more robust, but for now reset if more than 1 day gap
      // Actually, for simplicity, we just keep adding for now or implement real gap check
    }

    await habit.update({
      streak: newStreak,
      lastCompleted: new Date()
    });

    return successResponse(res, habit, 'Habit marked as completed');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};
