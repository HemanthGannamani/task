const { createOrder, verifyPayment } = require('../services/paymentService');
const { successResponse, errorResponse } = require('../utils/responseHandler');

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
    
    return successResponse(res, null, 'Payment verified successfully');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};
