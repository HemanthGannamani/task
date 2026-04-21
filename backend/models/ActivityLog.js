const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');

const ActivityLog = sequelize.define('ActivityLog', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  userId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'users',
      key: 'id'
    }
  },
  action: {
    type: DataTypes.STRING, // e.g., 'TASK_CREATED', 'STATUS_CHANGED', 'TIMER_STARTED'
    allowNull: false
  },
  details: {
    type: DataTypes.JSON, // e.g., { taskId: "...", oldStatus: "...", newStatus: "..." }
    allowNull: true
  },
  entityType: {
    type: DataTypes.STRING, // e.g., 'Task', 'TimeLog', 'Attendance'
    allowNull: true
  },
  entityId: {
    type: DataTypes.UUID,
    allowNull: true
  },
  organizationId: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'organizations',
      key: 'id'
    }
  }
}, {
  tableName: 'activity_logs',
  timestamps: true,
  underscored: true
});

module.exports = ActivityLog;
