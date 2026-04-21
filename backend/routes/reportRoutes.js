const express = require('express');
const router = express.Router();
const {
  getTodaySummary,
  submitReport,
  getReports,
  getTodayReport,
  downloadReport,
  getTeamReports
} = require('../controllers/reportController');
const { protect, authorize } = require('../middleware/auth');
const upload = require('../middleware/upload');

router.get('/download', protect, authorize('admin', 'manager'), downloadReport);
router.get('/', protect, getReports);
router.post('/', protect, upload.single('file'), submitReport);
router.get('/today', protect, getTodayReport);
router.get('/today-summary', protect, getTodaySummary);
router.get('/team', protect, authorize('admin', 'manager'), getTeamReports);

module.exports = router;
