const express = require('express');
const router = express.Router();
const { getOrganizations, createOrganization, deleteOrganization } = require('../controllers/organizationController');
const { getBranding, updateBranding } = require('../controllers/orgBrandingController');
const { protect, checkPermission } = require('../middleware/auth');

router.get('/', protect, getOrganizations);
router.post('/', protect, createOrganization);
router.get('/branding', protect, getBranding);
router.put('/branding', protect, checkPermission('ORG_MANAGE'), updateBranding);
router.delete('/:id', protect, deleteOrganization);

module.exports = router;
