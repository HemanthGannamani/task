const Razorpay = require('razorpay');
const crypto = require('crypto');

let razorpay = null;

if (process.env.RAZORPAY_KEY_ID && process.env.RAZORPAY_KEY_SECRET) {
  razorpay = new Razorpay({
    key_id: process.env.RAZORPAY_KEY_ID,
    key_secret: process.env.RAZORPAY_KEY_SECRET,
  });
} else {
  console.warn('⚠️ Razorpay NOT initialized: RAZORPAY_KEY_ID or RAZORPAY_KEY_SECRET missing.');
}

const createOrder = async (amount, currency = 'INR') => {
  if (!razorpay) {
    throw new Error('Payment service is not configured. Please add Razorpay keys to your environment.');
  }
  const options = {
    amount: amount * 100, // amount in the smallest currency unit (paise)
    currency,
    receipt: `receipt_${Date.now()}`,
  };

  return await razorpay.orders.create(options);
};

const verifyPayment = (orderId, paymentId, signature) => {
  const hmac = crypto.createHmac('sha256', process.env.RAZORPAY_KEY_SECRET);
  hmac.update(orderId + "|" + paymentId);
  const generatedSignature = hmac.digest('hex');
  return generatedSignature === signature;
};

module.exports = {
  createOrder,
  verifyPayment
};
