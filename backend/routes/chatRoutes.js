const express = require('express');
const router = express.Router();
const { getTaskChatHistory } = require('../controllers/chatController');
const { protect } = require('../middleware/auth');

router.use(protect);

router.get('/task/:taskId', getTaskChatHistory);

module.exports = router;
