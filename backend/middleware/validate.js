const { errorResponse } = require('../utils/responseHandler');

const validate = (schema, property = 'body') => {
  return (req, res, next) => {
    const { error } = schema.validate(req[property]);
    if (error) {
      const message = error.details.map(i => i.message).join(',');
      return errorResponse(res, message, 400);
    }
    next();
  };
};

module.exports = validate;
