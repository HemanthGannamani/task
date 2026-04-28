const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Habit = sequelize.define('Habit', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false
  },
  frequency: {
    type: DataTypes.ENUM('Daily', 'Weekly'),
    defaultValue: 'Daily'
  },
  streak: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  lastCompleted: {
    type: DataTypes.DATE,
    allowNull: true
  },
  userId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'users',
      key: 'id'
    }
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
  tableName: 'habits',
  timestamps: true,
  underscored: true
});

module.exports = Habit;
