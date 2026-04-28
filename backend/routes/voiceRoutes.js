const express = require('express');
const router = express.Router();
const { processVoiceCommand } = require('../controllers/voiceController');
const { protect } = require('../middleware/auth');

router.use(protect);
router.post('/process', processVoiceCommand);

module.exports = router;
