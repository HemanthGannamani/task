const { Message, User } = require('../models');

// @desc    Get task chat history
// @route   GET /api/v1/chat/task/:taskId
// @access  Private
exports.getTaskChatHistory = async (req, res) => {
  try {
    const { taskId } = req.params;
    
    // Authorization check - ensure user can access this task
    // Ideally use your TaskRepository to verify access
    
    const messages = await Message.findAll({
      where: {
        task_id: taskId,
        organization_id: req.organizationId
      },
      include: [
        { model: User, as: 'sender', attributes: ['id', 'name', 'profileImage'] }
      ],
      order: [['createdAt', 'ASC']]
    });

    res.status(200).json({
      success: true,
      data: messages
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};
