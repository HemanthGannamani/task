const Joi = require('joi');

const startTimeLogSchema = Joi.object({
  task_id: Joi.number().integer().required(),
  start_time: Joi.date().iso().default(() => new Date()),
});

const stopTimeLogSchema = Joi.object({
  time_log_id: Joi.number().integer().required(),
  end_time: Joi.date().iso().default(() => new Date()),
  description: Joi.string().allow('', null),
});

module.exports = {
  startTimeLogSchema,
  stopTimeLogSchema
};
