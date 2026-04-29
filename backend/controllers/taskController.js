const TaskRepository = require('../repositories/TaskRepository');
const UserRepository = require('../repositories/UserRepository');
const { Notification, User } = require('../models');
const { sendPushNotification } = require('../services/notificationService');
const socketService = require('../services/socketService');
const s3Service = require('../services/s3Service');
const { successResponse, errorResponse } = require('../utils/responseHandler');
const { logAction } = require('../utils/auditLogger');

// @desc    Create new task
// @route   POST /api/v1/tasks
// @access  Private (Admin, Manager)
exports.createTask = async (req, res) => {
  try {
    const { title, description, priority, type, dueDate, estimatedTime, assignedTo, parentId, blockedBy } = req.body;

    let attachmentUrl = null;
    if (req.file) {
      attachmentUrl = await s3Service.uploadFile(req.file);
    }

    const task = await TaskRepository.create({
      title,
      description,
      priority,
      type,
      dueDate,
      estimatedTime,
      assignedTo,
      parentId: parentId || null,
      blockedBy: blockedBy || null,
      createdBy: req.user.id,
      organizationId: req.organizationId,
      attachments: attachmentUrl
    });

    // Real-time update via Socket.io
    socketService.getIO().emit('task_updated', { type: 'CREATE', task });

    // Persistent Internal Notification
    if (assignedTo) {
      await Notification.create({
        recipient_id: assignedTo,
        organization_id: req.organizationId,
        type: 'TASK_ASSIGNED',
        title: 'New Task Assigned',
        message: `You have been assigned: ${title}`,
        metadata: { taskId: task.id }
      });

      const assignee = await UserRepository.findById(assignedTo);
      if (assignee && assignee.fcm_token) {
        await sendPushNotification(
          assignee.fcm_token,
          'New Task Assigned',
          `You have been assigned: ${title}`,
          { taskId: task.id.toString() }
        );
      }
      
      // Notify assignee directly via Socket if online
      socketService.sendToUser(assignedTo, 'notification', {
        title: 'New Task Assigned',
        message: `You have been assigned: ${title}`,
        taskId: task.id
      });
    }

    await logAction({
      action: 'TASK_CREATED',
      entityType: 'Task',
      entityId: task.id,
      userId: req.user.id,
      organizationId: req.organizationId,
      details: { title: task.title },
      req
    });

    return successResponse(res, task, 'Task created successfully', 201);
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Get all tasks
// @route   GET /api/v1/tasks
// @access  Private
exports.getTasks = async (req, res) => {
  try {
    let query = { organizationId: req.organizationId };

    // Filter by role/assignment
    if (!req.user.permissions.includes('TASK_VIEW_ALL')) {
      query.assignedTo = req.user.id;
    }

    // Filter by status
    if (req.query.status) {
      query.status = req.query.status;
    }

    // Filter by priority
    if (req.query.priority) {
      query.priority = req.query.priority;
    }

    // Default: Only show top-level tasks if parentId is not specified
    if (req.query.parentId === undefined) {
      query.parentId = null;
    } else if (req.query.parentId !== 'all') {
      query.parentId = req.query.parentId;
    }

    const tasks = await TaskRepository.findAll({
      where: query,
      include: [
        { model: User, as: 'assignee', attributes: ['id', 'name', 'phone'] },
        { model: User, as: 'creator', attributes: ['id', 'name'] },
        { model: 'Task', as: 'subtasks' }, { model: require('../models/Task'), as: 'blockingTask', attributes: ['id', 'title', 'status'] }
      ],
      order: [['createdAt', 'DESC']]
    });

    return successResponse(res, tasks, 'Tasks retrieved successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Get single task
// @route   GET /api/v1/tasks/:id
// @access  Private
exports.getTask = async (req, res) => {
  try {
    const task = await TaskRepository.findWithDetails(req.params.id);

    if (!task) {
      return errorResponse(res, 'Task not found', 404);
    }

    // Check ownership/permission and organization
    if (task.organizationId !== req.organizationId) {
      return errorResponse(res, 'Not authorized to view this task', 403);
    }

    const isEmployee = req.user.userRole && req.user.userRole.name === 'EMPLOYEE';
    if (isEmployee && task.assignedTo !== req.user.id) {
      return errorResponse(res, 'Not authorized to view this task', 403);
    }

    // If attachments exist and are S3 keys, get pre-signed URLs
    if (task.attachments && !task.attachments.startsWith('http')) {
      task.attachments = await s3Service.getPresignedUrl(task.attachments);
    }

    return successResponse(res, task);
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Update task
// @route   PUT /api/v1/tasks/:id
// @access  Private
exports.updateTask = async (req, res) => {
  try {
    let task = await TaskRepository.findById(req.params.id);

    if (!task) {
      return errorResponse(res, 'Task not found', 404);
    }

    // Authorization and Organization check
    if (task.organizationId !== req.organizationId) {
      return errorResponse(res, 'Not authorized to update this task', 403);
    }

    const oldStatus = task.status;
    const isEmployee = req.user.userRole && req.user.userRole.name === 'EMPLOYEE';
    
    let updateData = { ...req.body };
    if (req.file) {
      updateData.attachments = await s3Service.uploadFile(req.file);
    }

    if (isEmployee) {
      if (task.assignedTo !== req.user.id) {
        return errorResponse(res, 'Not authorized to update this task', 403);
      }
      // Employees can only update status
      const { status } = req.body;
      task = await TaskRepository.update(req.params.id, { status });
    } else {
      // Admin/Manager can update anything
      task = await TaskRepository.update(req.params.id, updateData);
    }

    // Award points if task is newly completed
    if (task.status === 'Completed' && oldStatus !== 'Completed' && task.assignedTo) {
      const user = await UserRepository.findById(task.assignedTo);
      if (user) {
        user.total_points += 20; // Match DB column name
        await user.save();
      }
    }

    // Broadcast update
    socketService.getIO().emit('task_updated', { type: 'UPDATE', task });

    return successResponse(res, task, 'Task updated successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Delete task
// @route   DELETE /api/v1/tasks/:id
// @access  Private (Admin, Manager)
exports.deleteTask = async (req, res) => {
  try {
    const task = await TaskRepository.findById(req.params.id);

    if (!task || task.organizationId !== req.organizationId) {
      return errorResponse(res, 'Task not found', 404);
    }

    await TaskRepository.delete(req.params.id);

    // Broadcast deletion
    socketService.getIO().emit('task_updated', { type: 'DELETE', taskId: req.params.id });

    return successResponse(res, {}, 'Task deleted successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Sync offline tasks/operations
// @route   POST /api/v1/tasks/sync
// @access  Private
exports.syncTasks = async (req, res) => {
  try {
    const item = req.body;
    // Basic sync logic. In a real app, 'item' would contain an action type,
    // entity type, and payload (e.g. { action: 'UPDATE_TASK', payload: { id: 1, status: 'Completed' } })
    // For now, we acknowledge the sync to clear the frontend queue.
    console.log(`[SYNC] Processing offline sync item for user ${req.user.id}:`, item);
    
    // Example: if it's a task update
    if (item.action === 'UPDATE_TASK' && item.payload && item.payload.id) {
      const task = await TaskRepository.findById(item.payload.id);
      if (task && (task.assignedTo === req.user.id || (req.user.userRole && req.user.userRole.name === 'ENTERPRISE_ADMIN'))) {
        await TaskRepository.update(item.payload.id, item.payload);
      }
    }

    return successResponse(res, {}, 'Sync processed successfully');
  } catch (error) {
    console.error('Sync Error:', error);
    return errorResponse(res, error.message);
  }
};

exports.generateShareToken = async (req, res) => {
  try {
    const crypto = require('crypto');
    const { Task } = require('../models');
    let task = await Task.findByPk(req.params.id);
    if (!task || task.organizationId !== req.organizationId) return res.status(404).json({ success: false, message: 'Task not found' });
    if (!task.shareToken) {
      task.shareToken = crypto.randomBytes(16).toString('hex');
      await task.save();
    }
    res.status(200).json({ success: true, data: { shareToken: task.shareToken }, message: 'Token generated' });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
};

exports.getPublicTask = async (req, res) => {
  try {
    const { Task, User } = require('../models');
    const task = await Task.findOne({
      where: { shareToken: req.params.shareToken },
      include: [{ model: User, as: 'assignee', attributes: ['name'] }]
    });
    if (!task) return res.status(404).json({ success: false, message: 'Invalid link' });
    res.status(200).json({ success: true, data: task });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
};

// @desc    Get all attachments for an organization
// @route   GET /api/v1/tasks/attachments
// @access  Private
exports.getAttachments = async (req, res) => {
  try {
    const { Task } = require('../models');
    const { Op } = require('sequelize');
    
    const tasks = await Task.findAll({
      where: {
        organization_id: req.organizationId,
        attachments: { [Op.ne]: null }
      },
      attributes: ['id', 'title', 'attachments', 'createdAt'],
      order: [['createdAt', 'DESC']]
    });

    return successResponse(res, tasks, 'Attachments retrieved successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Scan task image for AI extraction (OCR)
// @route   POST /api/v1/tasks/scan
// @access  Private
exports.scanTaskImage = async (req, res) => {
  try {
    if (!req.file) return errorResponse(res, 'No image provided', 400);

    const fs = require('fs');
    const { GoogleGenAI } = require('@google/genai');
    const genAI = new GoogleGenAI(process.env.GEMINI_API_KEY);
    const model = genAI.getGenerativeModel({ model: "gemini-2.5-flash" });

    let fileData;
    if (req.file.buffer) {
      fileData = req.file.buffer;
    } else if (req.file.path) {
      fileData = fs.readFileSync(req.file.path);
    } else {
      return errorResponse(res, 'Image data not accessible for scanning', 400);
    }

    const imageParts = [
      {
        inlineData: {
          data: fileData.toString("base64"),
          mimeType: req.file.mimetype
        }
      }
    ];

    const prompt = "Extract task information from this image. Return ONLY valid JSON: { \"title\": \"...\", \"description\": \"...\", \"priority\": \"High|Medium|Low\" }";
    const result = await model.generateContent([prompt, ...imageParts]);
    const aiResponse = await result.response;
    let text = aiResponse.text();
    
    if (text.startsWith('```json')) {
      text = text.replace(/```json/g, '').replace(/```/g, '').trim();
    } else if (text.startsWith('```')) {
      text = text.replace(/```/g, '').trim();
    }

    const taskData = JSON.parse(text);
    return successResponse(res, taskData, 'Image scanned successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

