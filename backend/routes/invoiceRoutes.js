const express = require('express');
const router = express.Router();
const { generateInvoice, getInvoices, getInvoice } = require('../controllers/invoiceController');
const { protect, checkPermission, checkPlan } = require('../middleware/auth');

router.use(protect);
router.use(checkPlan('Business'));

router.get('/', checkPermission('REPORT_VIEW'), getInvoices);
router.post('/generate/:taskId', checkPermission('TASK_CREATE'), generateInvoice);
router.get('/:id', getInvoice);

module.exports = router;
