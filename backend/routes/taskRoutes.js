const express = require('express');
const router = express.Router();
const {
  createTask,
  getTasks,
  getTask,
  updateTask,
  deleteTask,
  syncTasks,
  generateShareToken,
  getAttachments,
  scanTaskImage
} = require('../controllers/taskController');
const { protect, checkPermission, checkPlan } = require('../middleware/auth');
const logActivity = require('../middleware/activityLog');
const auditLogger = require('../middleware/auditLogger');
const upload = require('../middleware/upload');
const validate = require('../middleware/validate');
const { createTaskSchema, updateTaskSchema } = require('../dtos/taskDto');

router.get('/', protect, getTasks);
router.post('/scan', protect, upload.single('file'), scanTaskImage);
router.post('/', protect, checkPermission('TASK_CREATE'), upload.single('file'), validate(createTaskSchema), logActivity('TASK_CREATE', 'Task'), auditLogger('TASK_CREATE', 'Task'), createTask);
router.get('/attachments', protect, getAttachments);
router.get('/:id', protect, getTask);
router.put('/:id', protect, upload.single('file'), validate(updateTaskSchema), logActivity('TASK_UPDATE', 'Task'), updateTask);
router.delete('/:id', protect, checkPermission('TASK_DELETE'), logActivity('TASK_DELETE', 'Task'), auditLogger('TASK_DELETE', 'Task'), deleteTask);
router.post('/sync', protect, syncTasks);
router.post('/:id/share', protect, checkPlan('Premium'), generateShareToken);

module.exports = router;
