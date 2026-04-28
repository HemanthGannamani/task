const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Organization = sequelize.define('Organization', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false
  },
  slug: {
    type: DataTypes.STRING,
    allowNull: false,
    unique: true
  },
  subscriptionPlan: {
    type: DataTypes.ENUM('Free', 'Premium', 'Business'),
    defaultValue: 'Free'
  },
  ownerId: {
    type: DataTypes.UUID,
    allowNull: true // Assigned after user creation
  },
  logo: {
    type: DataTypes.STRING,
    allowNull: true
  },
  gstNumber: {
    type: DataTypes.STRING,
    allowNull: true
  },
  address: {
    type: DataTypes.TEXT,
    allowNull: true
  },
  primaryColor: {
    type: DataTypes.STRING,
    defaultValue: '#00C853'
  },
  brandSettings: {
    type: DataTypes.JSON,
    defaultValue: {
      showLogoInAppBar: true,
      customFont: 'Outfit'
    }
  },
  settings: {
    type: DataTypes.JSON,
    defaultValue: {}
  }
}, {
  tableName: 'organizations',
  timestamps: true,
  paranoid: true,
  underscored: true
});

module.exports = Organization;
