const { createOrder, verifyPayment } = require('../services/paymentService');
const { successResponse, errorResponse } = require('../utils/responseHandler');
const { Subscription, User } = require('../models');

// @desc    Create a Razorpay order
// @route   POST /api/payments/razorpay/order
// @access  Private
exports.createRazorpayOrder = async (req, res) => {
  try {
    const { planId, currency } = req.body;
    
    // Define subscription plans catalogue (in production, this should ideally be in DB)
    const plans = {
      'premium': { amount: 999 },
      'business': { amount: 4999 }
    };

    if (!planId || !plans[planId.toLowerCase()]) {
      return errorResponse(res, 'Invalid or missing plan ID', 400);
    }
    
    const finalAmount = plans[planId.toLowerCase()].amount;
    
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

    const { planId = 'premium' } = req.body;
    const plans = {
      'premium': { name: 'Premium', amount: 999 },
      'business': { name: 'Business', amount: 4999 }
    };
    
    const plan = plans[planId.toLowerCase()] || plans['premium'];
    const planName = plan.name;
    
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
      amount: plan.amount
    });
    
    return successResponse(res, null, 'Payment verified successfully and subscription activated');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

// @desc    Razorpay Webhook for async payment processing
// @route   POST /api/payments/razorpay/webhook
// @access  Public
exports.razorpayWebhook = async (req, res) => {
  try {
    const crypto = require('crypto');
    const secret = process.env.RAZORPAY_WEBHOOK_SECRET || 'test_webhook_secret';
    
    // Verify Webhook Signature
    const shasum = crypto.createHmac('sha256', secret);
    shasum.update(JSON.stringify(req.body));
    const digest = shasum.digest('hex');

    if (digest !== req.headers['x-razorpay-signature']) {
      return res.status(400).json({ status: 'ignored', message: 'Invalid signature' });
    }

    const event = req.body.event;

    if (event === 'payment.captured') {
      const paymentEntity = req.body.payload.payment.entity;
      // In a real scenario, you'd lookup the order metadata to find the user and plan.
      console.log(`[WEBHOOK] Payment captured successfully: ${paymentEntity.id}`);
      // Perform DB updates here if necessary or handle in verify route
    }

    // Always return 200 OK to Razorpay so it stops retrying
    return res.status(200).json({ status: 'ok' });
  } catch (error) {
    console.error('Webhook Error:', error);
    return res.status(500).json({ status: 'error', message: error.message });
  }
};
