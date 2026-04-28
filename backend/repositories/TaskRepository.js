const BaseRepository = require('./BaseRepository');
const { Task } = require('../models');

class TaskRepository extends BaseRepository {
  constructor() {
    super(Task);
  }

  async findByAssignee(userId, options = {}) {
    return await this.model.findAll({
      where: { assigned_to: userId },
      ...options
    });
  }

  async findWithDetails(id) {
    return await this.model.findByPk(id, {
      include: ['assignee', 'creator', 'subtasks', 'blockingTask', 'TimeLogs', 'Comments']
    });
  }
}

module.exports = new TaskRepository();
