const express = require('express');
const router = express.Router();
const { getPublicTask } = require('../controllers/taskController');

// @desc    Get public task details
// @route   GET /api/v1/public/task/:shareToken
// @access  Public
router.get('/task/:shareToken', getPublicTask);

module.exports = router;
