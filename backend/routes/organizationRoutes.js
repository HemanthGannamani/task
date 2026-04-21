const express = require('express');
const router = express.Router();
const { getOrganizations, createOrganization, deleteOrganization } = require('../controllers/organizationController');
const { protect } = require('../middleware/auth');

router.get('/', protect, getOrganizations);
router.post('/', protect, createOrganization);
router.delete('/:id', protect, deleteOrganization);

module.exports = router;
