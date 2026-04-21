const express = require('express');
const router = express.Router();
const { getUsersStatus, updateFcmToken, updateProfile, getAllUsers, createUser, updateStatus, deleteUser } = require('../controllers/userController');
const { protect, checkPermission } = require('../middleware/auth');

router.get('/', protect, checkPermission('USER_MANAGE'), getAllUsers);
router.post('/', protect, checkPermission('USER_MANAGE'), createUser);
router.get('/status', protect, checkPermission('USER_MANAGE'), getUsersStatus);
router.get('/team-members', protect, getAllUsers); // Use same controller but lower perm requirement for tasks
router.put('/profile', protect, updateProfile);
router.put('/fcm-token', protect, updateFcmToken);
router.put('/:id/status', protect, checkPermission('USER_MANAGE'), updateStatus);
router.delete('/:id', protect, checkPermission('USER_MANAGE'), deleteUser);

module.exports = router;
