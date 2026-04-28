const { createOrder, verifyPayment } = require('../services/paymentService');
const { successResponse, errorResponse } = require('../utils/responseHandler');
const { Subscription, User } = require('../models');

// @desc    Create a Razorpay order
// @route   POST /api/payments/razorpay/order
// @access  Private
exports.createRazorpayOrder = async (req, res) => {
  try {
    const { amount, currency } = req.body;
    
    // Default amount for testing if not provided
    const finalAmount = amount || 100; 
    
    const order = await createOrder(finalAmount, currency || 'INR');
    
    return successResponse(res, {
      order_id: order.id,
      amount: order.amount,
      currency: order.currency
    }, 'Razorpay order created');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Verify Razorpay payment
// @route   POST /api/payments/razorpay/verify
// @access  Private
exports.verifyRazorpayPayment = async (req, res) => {
  try {
    const { razorpay_order_id, razorpay_payment_id, razorpay_signature } = req.body;
    
    const isValid = verifyPayment(razorpay_order_id, razorpay_payment_id, razorpay_signature);
    
    if (!isValid) {
      return errorResponse(res, 'Invalid payment signature', 400);
    }

    // Determine plan from amount (mock logic, ideally passed via req.body or retrieved via order metadata)
    const { planName = 'Premium' } = req.body;
    
    // Update or create subscription
    const user = await User.findByPk(req.user.id);
    if (user) {
      user.subscriptionPlan = planName;
      await user.save();
    }

    const endDate = new Date();
    endDate.setMonth(endDate.getMonth() + 1); // 1 month subscription

    await Subscription.create({
      userId: req.user.id,
      organizationId: req.user.organizationId,
      planName: planName,
      status: 'active',
      startDate: new Date(),
      endDate: endDate,
      paymentId: razorpay_payment_id,
      amount: req.body.amount || 0
    });
    
    return successResponse(res, null, 'Payment verified successfully and subscription activated');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};
