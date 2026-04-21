/**
 * GST Calculation Utility for Indian SaaS
 */

const calculateGST = (amount, rate = 18) => {
  const gstAmount = (amount * rate) / 100;
  const total = parseFloat(amount) + parseFloat(gstAmount);
  
  return {
    baseAmount: parseFloat(amount).toFixed(2),
    gstAmount: gstAmount.toFixed(2),
    cgst: (gstAmount / 2).toFixed(2),
    sgst: (gstAmount / 2).toFixed(2),
    total: total.toFixed(2),
    rate: rate
  };
};

module.exports = { calculateGST };
