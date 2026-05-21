const express = require('express');
const router = express.Router();
const { login, getMe, setupMFA, verifyMFA, mfaChallenge, sendOtp, verifyOtp } = require('../controllers/authController');
const { protect } = require('../middleware/auth');

// Backend-driven OTP (no Firebase reCAPTCHA needed)
router.post('/send-otp', sendOtp);
router.post('/verify-otp', verifyOtp);

router.post('/login', login);
router.get('/me', protect, getMe);

// MFA Routes
router.post('/mfa/setup', protect, setupMFA);
router.post('/mfa/verify', protect, verifyMFA);
router.post('/mfa/challenge', mfaChallenge);

module.exports = router;
