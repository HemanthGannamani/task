const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const NotificationPreference = sequelize.define('NotificationPreference', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  userId: {
    type: DataTypes.UUID,
    allowNull: false
  },
  taskAssigned: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  },
  highPriority: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  },
  mentions: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  },
  emailAlerts: {
    type: DataTypes.BOOLEAN,
    defaultValue: false
  },
  pushAlerts: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  }
}, {
  tableName: 'notification_preferences',
  timestamps: true,
  underscored: true
});

module.exports = NotificationPreference;
