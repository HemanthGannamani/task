const express = require('express');
const router = express.Router();
const { getIntegrations, saveIntegration, testWebhook } = require('../controllers/integrationController');
const { protect, authorize } = require('../middleware/auth');

router.use(protect);

router.get('/', getIntegrations);
// Only admins or enterprise admins can modify integrations
router.post('/', authorize('admin', 'enterprise_admin'), saveIntegration);
router.post('/test', authorize('admin', 'enterprise_admin'), testWebhook);

module.exports = router;
