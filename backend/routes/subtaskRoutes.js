const express = require('express');
const router = express.Router();
const { createSubtask, getSubtasks, updateSubtaskStatus } = require('../controllers/subtaskController');
const { protect, authorize } = require('../middleware/auth');

router.use(protect);

router.post('/', authorize('admin', 'manager'), createSubtask);
router.get('/:parentId', getSubtasks);
router.patch('/:id/status', updateSubtaskStatus);

module.exports = router;
