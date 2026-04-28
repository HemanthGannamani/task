const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');

const Task = sequelize.define('Task', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  title: {
    type: DataTypes.STRING,
    allowNull: false
  },
  description: {
    type: DataTypes.TEXT,
    allowNull: true
  },
  priority: {
    type: DataTypes.ENUM('Low', 'Medium', 'High'),
    defaultValue: 'Medium'
  },
  type: {
    type: DataTypes.ENUM('Tech', 'Non-tech'),
    defaultValue: 'Non-tech'
  },
  dueDate: {
    type: DataTypes.DATE,
    allowNull: true
  },
  estimatedTime: {
    type: DataTypes.INTEGER, // In minutes
    defaultValue: 0
  },
  status: {
    type: DataTypes.ENUM('Not Started', 'In Progress', 'Blocked', 'Completed'),
    defaultValue: 'Not Started'
  },
  parentId: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'tasks',
      key: 'id'
    }
  },
  assignedTo: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'users',
      key: 'id'
    }
  },
  createdBy: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'users',
      key: 'id'
    }
  },
  attachments: {
    type: DataTypes.STRING,
    allowNull: true
  },
  isRecurring: {
    type: DataTypes.BOOLEAN,
    defaultValue: false
  },
  recurringPattern: {
    type: DataTypes.ENUM('None', 'Daily', 'Weekly', 'Monthly'),
    defaultValue: 'None'
  },
  organizationId: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'organizations',
      key: 'id'
    }
  },
  shareToken: {
    type: DataTypes.STRING,
    allowNull: true,
    unique: true
  },
  blockedBy: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'tasks',
      key: 'id'
    }
  }
}, {
  tableName: 'tasks',
  timestamps: true,
  paranoid: true, // Enables Soft Deletes
  underscored: true
});

module.exports = Task;
