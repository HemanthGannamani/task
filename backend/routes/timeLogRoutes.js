const express = require('express');
const router = express.Router();
const {
  startTimeLog,
  stopTimeLog,
  getTaskLogs
} = require('../controllers/timeLogController');
const { protect } = require('../middleware/auth');

router.post('/start', protect, startTimeLog);
router.put('/stop', protect, stopTimeLog);
router.get('/active', protect, require('../controllers/timeLogController').getActiveTimer);
router.get('/task/:taskId', protect, getTaskLogs);

module.exports = router;
