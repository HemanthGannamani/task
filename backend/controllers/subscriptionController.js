const { User, Subscription } = require('../models');
const { createOrder, verifyPayment } = require('../services/paymentService');
const { successResponse, errorResponse } = require('../utils/responseHandler');

const getSubscriptionStatus = async (req, res) => {
  try {
    const subscription = await Subscription.findOne({
      where: { userId: req.user.id, status: 'Active' },
      order: [['createdAt', 'DESC']]
    });

    return successResponse(res, subscription || { plan_type: 'Free', status: 'Active' });
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

const initiateSubscription = async (req, res) => {
  try {
    const { plan_type, amount } = req.body;
    
    // Create Razorpay Order
    const order = await createOrder(amount);
    
    return successResponse(res, {
      order_id: order.id,
      amount: order.amount,
      currency: order.currency,
      plan_type
    }, 'Payment order initiated');
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

const verifyAndUpgrade = async (req, res) => {
  try {
    const { razorpay_order_id, razorpay_payment_id, razorpay_signature, plan_type, amount } = req.body;
    
    // Verify signature
    const isValid = verifyPayment(razorpay_order_id, razorpay_payment_id, razorpay_signature);
    
    if (!isValid) {
      return errorResponse(res, 'Invalid payment signature', 400);
    }
    
    const user = await User.findByPk(req.user.id);
    user.subscription_plan = plan_type; // Match DB column name from migration
    await user.save();

    const newSubscription = await Subscription.create({
      userId: user.id,
      plan_type,
      amount_paid: amount,
      razorpay_payment_id,
      razorpay_order_id,
      start_date: new Date(),
      expiry_date: new Date(new Date().setFullYear(new Date().getFullYear() + 1)),
      status: 'Active'
    });

    return successResponse(res, {
      subscription: newSubscription,
      user: {
        id: user.id,
        username: user.username,
        subscription_plan: user.subscription_plan
      }
    }, `Successfully upgraded to ${plan_type} plan.`);
  } catch (error) {
    return errorResponse(res, error.message);
  }
};

module.exports = {
  getSubscriptionStatus,
  initiateSubscription,
  verifyAndUpgrade
};

