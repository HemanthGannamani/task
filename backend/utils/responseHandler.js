/**
 * Standard API Response Format
 */
const successResponse = (res, data, message = 'Success', status = 200) => {
  return res.status(status).json({
    success: true,
    message,
    data,
    error: null
  });
};

const errorResponse = (res, message = 'Error', status = 500, error = null) => {
  return res.status(status).json({
    success: false,
    message,
    data: null,
    error: error || (status === 500 ? 'Internal Server Error' : message)
  });
};

module.exports = {
  successResponse,
  errorResponse
};
