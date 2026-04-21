const { Comment, Task, User, ActivityLog, Notification } = require('../models');
const { sendPushNotification } = require('../services/notificationService');
 industrial_log: // Added for missing service import

// @desc    Add comment to a task
// @route   POST /api/comments
// @access  Private
exports.addComment = async (req, res) => {
  try {
    const { taskId, comment, attachments } = req.body;

    const task = await Task.findByPk(taskId);
    if (!task) {
      return res.status(404).json({ success: false, message: 'Task not found' });
    }

    const newComment = await Comment.create({
      taskId,
      userId: req.user.id,
      comment,
      attachments
    });

    // Log activity
    await ActivityLog.create({
      userId: req.user.id,
      action: 'COMMENT_ADDED',
      entityType: 'Task',
      entityId: taskId,
      details: { comment: comment.substring(0, 50) + '...' }
    });

    // Send Notification to assignee or creator (whoever is NOT the commenter)
    const assigneeId = task.assignedTo;
    const creatorId = task.createdById;
    const notifierId = (assigneeId === req.user.id) ? creatorId : assigneeId;

    if (notifierId) {
      // Persistent Internal Notification
      await Notification.create({
        recipient_id: notifierId,
        organization_id: task.organizationId,
        type: 'COMMENT_ADDED',
        title: 'New Comment',
        message: `${req.user.name} commented on your task`,
        metadata: { taskId, commentId: newComment.id }
      });

      const notifier = await User.findByPk(notifierId);
      if (notifier && notifier.fcmToken) {
        await sendPushNotification(
          notifier.fcmToken,
          'New Comment',
          `${req.user.name} commented: ${comment.substring(0, 30)}...`,
          { taskId: taskId.toString() }
        );
      }
    }

    res.status(201).json({
      success: true,
      data: newComment
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Get comments for a task
// @route   GET /api/comments/task/:taskId
// @access  Private
exports.getTaskComments = async (req, res) => {
  try {
    const comments = await Comment.findAll({
      where: { taskId: req.params.taskId },
      include: [{ model: User, attributes: ['id', 'name'] }],
      order: [['created_at', 'ASC']]
    });

    res.status(200).json({
      success: true,
      data: comments
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};
