const express = require('express');
const router = express.Router();
const { getWorkspaces, createWorkspace, deleteWorkspace } = require('../controllers/workspaceController');
const { protect, authorize } = require('../middleware/auth');
const auditLogger = require('../middleware/auditLogger');

router.use(protect);

router.get('/', getWorkspaces);
router.post('/', authorize('super_admin', 'admin'), auditLogger('WORKSPACE_CREATE', 'Workspace'), createWorkspace);
router.delete('/:id', authorize('super_admin', 'admin'), auditLogger('WORKSPACE_DELETE', 'Workspace'), deleteWorkspace);

module.exports = router;
