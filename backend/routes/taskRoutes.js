const express = require('express');
const router = express.Router();
const {
  createTask,
  getTasks,
  getTask,
  updateTask,
  deleteTask
} = require('../controllers/taskController');
const { protect, checkPermission } = require('../middleware/auth');
const logActivity = require('../middleware/activityLog');
const auditLogger = require('../middleware/auditLogger');
const upload = require('../middleware/upload');
const validate = require('../middleware/validate');
const { createTaskSchema, updateTaskSchema } = require('../dtos/taskDto');

router.get('/', protect, getTasks);
router.post('/', protect, checkPermission('TASK_CREATE'), upload.single('file'), validate(createTaskSchema), logActivity('TASK_CREATE', 'Task'), auditLogger('TASK_CREATE', 'Task'), createTask);
router.get('/:id', protect, getTask);
router.put('/:id', protect, upload.single('file'), validate(updateTaskSchema), logActivity('TASK_UPDATE', 'Task'), updateTask);
router.delete('/:id', protect, checkPermission('TASK_DELETE'), logActivity('TASK_DELETE', 'Task'), auditLogger('TASK_DELETE', 'Task'), deleteTask);

module.exports = router;

