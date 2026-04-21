const { Task, User } = require('../models');

// @desc    Create a subtask
// @route   POST /api/subtasks
// @access  Private (Manager/Admin)
exports.createSubtask = async (req, res) => {
  try {
    const { parentId, title, description, assignedTo, priority, estimatedTime } = req.body;

    // Verify parent exists
    const parentTask = await Task.findByPk(parentId);
    if (!parentTask) {
      return res.status(404).json({ success: false, message: 'Parent task not found' });
    }

    const subtask = await Task.create({
      title,
      description,
      parentId,
      assignedTo,
      priority,
      estimatedTime,
      createdBy: req.user.id,
      organizationId: req.user.organizationId,
      status: 'Not Started'
    });

    res.status(201).json({
      success: true,
      data: subtask
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Get all subtasks for a parent task
// @route   GET /api/subtasks/:parentId
// @access  Private
exports.getSubtasks = async (req, res) => {
  try {
    const subtasks = await Task.findAll({
      where: { parentId: req.params.parentId },
      include: [{ model: User, as: 'assignee', attributes: ['id', 'name', 'phone'] }]
    });

    res.status(200).json({
      success: true,
      count: subtasks.length,
      data: subtasks
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Update subtask status
// @route   PATCH /api/subtasks/:id/status
// @access  Private
exports.updateSubtaskStatus = async (req, res) => {
  try {
    const { status } = req.body;
    let subtask = await Task.findByPk(req.params.id);

    if (!subtask) {
      return res.status(404).json({ success: false, message: 'Subtask not found' });
    }

    subtask.status = status;
    await subtask.save();

    res.status(200).json({
      success: true,
      data: subtask
    });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};
