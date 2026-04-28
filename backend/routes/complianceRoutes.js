const express = require('express');
const router = express.Router();
const { requestAccountDeletion } = require('../controllers/complianceController');
const { protect } = require('../middleware/auth');

router.post('/request-deletion', protect, requestAccountDeletion);

module.exports = router;
