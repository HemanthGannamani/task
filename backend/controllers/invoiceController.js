const { Invoice, Task, TimeLog, Organization } = require('../models');
const { successResponse, errorResponse } = require('../utils/responseHandler');

// @desc    Generate invoice for a task
// @route   POST /api/v1/invoices/generate/:taskId
// @access  Private (Admin, Manager)
exports.generateInvoice = async (req, res) => {
  try {
    const { taskId } = req.params;
    const { hourlyRate = 50, currency = 'USD', clientEmail } = req.body;

    const task = await Task.findByPk(taskId, {
      include: [{ model: TimeLog }]
    });

    if (!task) {
      return errorResponse(res, 'Task not found', 404);
    }

    if (task.organizationId !== req.organizationId) {
      return errorResponse(res, 'Not authorized', 403);
    }

    // Calculate total duration in hours
    const totalMinutes = task.TimeLogs.reduce((sum, log) => sum + (log.duration || 0), 0);
    const totalHours = totalMinutes / 60;
    const amount = (totalHours * hourlyRate).toFixed(2);

    const invoice = await Invoice.create({
      amount,
      currency,
      taskId,
      organizationId: req.organizationId,
      clientEmail: clientEmail || null,
      dueDate: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000), // 7 days from now
      metadata: {
        totalHours: totalHours.toFixed(2),
        hourlyRate,
        totalMinutes
      }
    });

    return successResponse(res, invoice, 'Invoice generated successfully', 201);
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Get all invoices for organization
// @route   GET /api/v1/invoices
// @access  Private (Admin, Manager)
exports.getInvoices = async (req, res) => {
  try {
    const invoices = await Invoice.findAll({
      where: { organizationId: req.organizationId },
      include: [{ model: Task, attributes: ['title'] }],
      order: [['createdAt', 'DESC']]
    });

    return successResponse(res, invoices, 'Invoices retrieved successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Get single invoice
// @route   GET /api/v1/invoices/:id
// @access  Private
exports.getInvoice = async (req, res) => {
  try {
    const invoice = await Invoice.findByPk(req.params.id, {
      include: [{ model: Task }]
    });

    if (!invoice || invoice.organizationId !== req.organizationId) {
      return errorResponse(res, 'Invoice not found', 404);
    }

    return successResponse(res, invoice);
  } catch (error) {
    return errorResponse(res, error.message);
  }
};
