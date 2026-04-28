const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const UserReward = sequelize.define('UserReward', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  userId: {
    type: DataTypes.UUID,
    allowNull: false
  },
  rewardId: {
    type: DataTypes.UUID,
    allowNull: false
  },
  redeemedAt: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  }
}, {
  tableName: 'user_rewards',
  timestamps: false,
  underscored: true
});

module.exports = UserReward;
