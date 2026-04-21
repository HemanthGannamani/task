const express = require('express');
const router = express.Router();
const { login, getMe, setupMFA, verifyMFA, mfaChallenge } = require('../controllers/authController');
const { protect } = require('../middleware/auth');

router.post('/login', login);
router.get('/me', protect, getMe);

// MFA Routes
router.post('/mfa/setup', protect, setupMFA);
router.post('/mfa/verify', protect, verifyMFA);
router.post('/mfa/challenge', mfaChallenge);

module.exports = router;
