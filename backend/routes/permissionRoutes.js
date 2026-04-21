const express = require('express');
const router = express.Router();
const { assignRole, createRole, getPermissions, getRoles } = require('../controllers/permissionController');
const { protect, checkPermission } = require('../middleware/auth');

router.get('/', protect, getPermissions);
router.get('/roles', protect, getRoles);
router.post('/role', protect, checkPermission('MANAGE_ROLES'), createRole);
router.put('/assign', protect, checkPermission('MANAGE_USERS'), assignRole);

module.exports = router;
