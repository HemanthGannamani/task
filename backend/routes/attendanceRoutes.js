const express = require('express');
const router = express.Router();
const {
  punchIn,
  punchOut,
  getTodayAttendance
} = require('../controllers/attendanceController');
const { protect } = require('../middleware/auth');

router.post('/punch-in', protect, punchIn);
router.post('/punch-out', protect, punchOut);
router.get('/today', protect, getTodayAttendance);

module.exports = router;
