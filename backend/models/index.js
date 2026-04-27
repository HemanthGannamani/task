const sequelize = require('../config/database');
const User = require('./User');
const Task = require('./Task');
const TimeLog = require('./TimeLog');
const Report = require('./Report');
const Comment = require('./Comment');
const Attendance = require('./Attendance');
const ActivityLog = require('./ActivityLog');
const Engagement = require('./Engagement');
const Subscription = require('./Subscription');
const Organization = require('./Organization');
const Permission = require('./Permission');
const Role = require('./Role');
const RolePermission = require('./RolePermission');
const Notification = require('./Notification');
const AuditLog = require('./AuditLog');
const Workspace = require('./Workspace');

// Organization Relationships
Organization.hasMany(User, { foreignKey: 'organization_id' });
Organization.hasMany(Role, { foreignKey: 'organization_id' });
Organization.hasMany(Task, { foreignKey: 'organization_id' });
Organization.hasMany(TimeLog, { foreignKey: 'organization_id' });
Organization.hasMany(Report, { foreignKey: 'organization_id' });
Organization.hasMany(Attendance, { foreignKey: 'organization_id' });
Organization.hasMany(Comment, { foreignKey: 'organization_id' });
Organization.hasMany(ActivityLog, { foreignKey: 'organization_id' });
Organization.hasMany(Engagement, { foreignKey: 'organization_id' });
Organization.hasMany(Subscription, { foreignKey: 'organization_id' });
Organization.hasMany(Notification, { foreignKey: 'organization_id' });
Organization.hasMany(Workspace, { foreignKey: 'organization_id' });
Organization.hasMany(ActivityLog, { foreignKey: 'organization_id' });

// User Relationships
User.belongsTo(Organization, { foreignKey: 'organization_id', as: 'organization' });
User.belongsTo(Role, { foreignKey: 'role_id', as: 'userRole' });
User.hasMany(Task, { foreignKey: 'assigned_to', as: 'assignedTasks' });
User.hasMany(Task, { foreignKey: 'created_by', as: 'createdTasks' });
User.hasMany(TimeLog, { foreignKey: 'user_id' });
User.hasMany(Report, { foreignKey: 'user_id' });
User.hasMany(Comment, { foreignKey: 'user_id' });
User.hasMany(Attendance, { foreignKey: 'user_id' });
User.hasMany(ActivityLog, { foreignKey: 'user_id' });
User.hasMany(Engagement, { foreignKey: 'user_id' });
User.hasMany(Subscription, { foreignKey: 'user_id' });
User.hasMany(Notification, { foreignKey: 'recipient_id', as: 'notifications' });

// Role & Permission Relationships
Role.belongsTo(Organization, { foreignKey: 'organization_id' });
Role.belongsToMany(Permission, { through: RolePermission, foreignKey: 'role_id' });
Permission.belongsToMany(Role, { through: RolePermission, foreignKey: 'permission_id' });

// Task Relationships
Task.belongsTo(Organization, { foreignKey: 'organization_id' });
Task.belongsTo(User, { foreignKey: 'assigned_to', as: 'assignee' });
Task.belongsTo(User, { foreignKey: 'created_by', as: 'creator' });
Task.hasMany(TimeLog, { foreignKey: 'task_id' });
Task.hasMany(Comment, { foreignKey: 'task_id' });
Task.hasMany(Task, { foreignKey: 'parent_id', as: 'subtasks' });

// TimeLog Relationships
TimeLog.belongsTo(Organization, { foreignKey: 'organization_id' });
TimeLog.belongsTo(Task, { foreignKey: 'task_id' });
TimeLog.belongsTo(User, { foreignKey: 'user_id' });

// Report Relationships
Report.belongsTo(Organization, { foreignKey: 'organization_id' });
Report.belongsTo(User, { foreignKey: 'user_id' });

// Comment Relationships
Comment.belongsTo(Organization, { foreignKey: 'organization_id' });
Comment.belongsTo(Task, { foreignKey: 'task_id' });
Comment.belongsTo(User, { foreignKey: 'user_id' });

// Attendance Relationships
Attendance.belongsTo(Organization, { foreignKey: 'organization_id' });
Attendance.belongsTo(User, { foreignKey: 'user_id' });

// Engagement Relationships
Engagement.belongsTo(Organization, { foreignKey: 'organization_id' });
Engagement.belongsTo(User, { foreignKey: 'user_id' });

// Subscription Relationships
Subscription.belongsTo(Organization, { foreignKey: 'organization_id' });
Subscription.belongsTo(User, { foreignKey: 'user_id' });

// Notification Relationships
Notification.belongsTo(Organization, { foreignKey: 'organization_id' });
Notification.belongsTo(User, { foreignKey: 'recipient_id', as: 'recipient' });

// Workspace Relationships
Workspace.belongsTo(Organization, { foreignKey: 'organization_id' });
Workspace.hasMany(User, { foreignKey: 'workspace_id', as: 'residents' });
User.belongsTo(Workspace, { foreignKey: 'workspace_id', as: 'workspace' });

module.exports = {
  sequelize,
  User,
  Task,
  TimeLog,
  Report,
  Comment,
  Attendance,
  ActivityLog,
  Engagement,
  Subscription,
  Organization,
  Permission,
  Role,
  RolePermission,
  Notification,
  Workspace
};
