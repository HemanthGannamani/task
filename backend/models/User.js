const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { encrypt } = require('../utils/encryption');

const User = sequelize.define('User', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  phone: {
    type: DataTypes.STRING(512),
    allowNull: false,
    unique: true
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false
  },
  email: {
    type: DataTypes.STRING(512),
    allowNull: true
  },
  emailHash: {
    type: DataTypes.STRING,
    allowNull: true,
    unique: true,
    field: 'email_hash'
  },
  phoneHash: {
    type: DataTypes.STRING,
    allowNull: true,
    unique: true,
    field: 'phone_hash'
  },
  roleId: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'roles',
      key: 'id'
    }
  },
  fcmToken: {
    type: DataTypes.STRING,
    allowNull: true
  },
  isActive: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  },
  currentStreak: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  totalPoints: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  languagePreference: {
    type: DataTypes.STRING(5),
    defaultValue: 'en',
    validate: { isIn: [['en', 'hi', 'te', 'ta', 'kn', 'ml']] }
  },
  subscriptionPlan: {
    type: DataTypes.STRING(20),
    defaultValue: 'Free',
    validate: { isIn: [['Free', 'Premium', 'Business']] }
  },
  lastLatitude: {
    type: DataTypes.FLOAT,
    allowNull: true
  },
  lastLongitude: {
    type: DataTypes.FLOAT,
    allowNull: true
  },
  lastLocationUpdate: {
    type: DataTypes.DATE,
    allowNull: true
  },
    organizationId: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'organizations',
      key: 'id'
    }
  },
  workspaceId: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'workspaces',
      key: 'id'
    },
    field: 'workspace_id'
  },
  password: {
    type: DataTypes.STRING,
    allowNull: true // Null for mobile users who only use Phone OTP
  },
  mfaSecret: {
    type: DataTypes.STRING(512),
    allowNull: true
  },
  mfaBackupCodes: {
    type: DataTypes.JSON, // Encrypted array of codes
    allowNull: true
  },
  failedLoginAttempts: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  lockoutUntil: {
    type: DataTypes.DATE,
    allowNull: true
  }
}, {
  tableName: 'users',
  timestamps: true,
  paranoid: true, // Enables Soft Deletes (deleted_at)
  underscored: true,
  hooks: {
    beforeCreate: (user) => {
      const crypto = require('crypto');
      if (user.phone) {
        user.phoneHash = crypto.createHash('sha256').update(user.phone).digest('hex');
        user.phone = encrypt(user.phone);
      }
      if (user.email) {
        user.emailHash = crypto.createHash('sha256').update(user.email).digest('hex');
        user.email = encrypt(user.email);
      }
    },
    beforeUpdate: (user) => {
      const crypto = require('crypto');
      if (user.changed('phone') && user.phone) {
        user.phoneHash = crypto.createHash('sha256').update(user.phone).digest('hex');
        user.phone = encrypt(user.phone);
      }
      if (user.changed('email') && user.email) {
        user.emailHash = crypto.createHash('sha256').update(user.email).digest('hex');
        user.email = encrypt(user.email);
      }
    }
  }
});

module.exports = User;

