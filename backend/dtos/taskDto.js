const Joi = require('joi');

const createTaskSchema = Joi.object({
  title: Joi.string().min(3).max(100).required(),
  description: Joi.string().allow('', null),
  priority: Joi.string().valid('Low', 'Medium', 'High').default('Medium'),
  status: Joi.string().valid('Pending', 'In Progress', 'Completed', 'On Hold').default('Pending'),
  due_date: Joi.date().iso().allow(null),
  assigned_to: Joi.number().integer().optional(),
  organization_id: Joi.number().integer().required()
});

const updateTaskSchema = Joi.object({
  title: Joi.string().min(3).max(100),
  description: Joi.string().allow('', null),
  priority: Joi.string().valid('Low', 'Medium', 'High'),
  status: Joi.string().valid('Pending', 'In Progress', 'Completed', 'On Hold'),
  due_date: Joi.date().iso().allow(null),
  assigned_to: Joi.number().integer(),
  progress: Joi.number().min(0).max(100)
});

module.exports = {
  createTaskSchema,
  updateTaskSchema
};
