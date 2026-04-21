const { Permission, Role, RolePermission, sequelize } = require('./models');

const seedDB = async () => {
  try {
    // 1. Create Default Permissions
    const permissions = [
      { name: 'ALL', description: 'Super Admin - All Permissions' },
      { name: 'TASK_CREATE', description: 'Can create tasks' },
      { name: 'TASK_EDIT', description: 'Can edit tasks' },
      { name: 'TASK_DELETE', description: 'Can delete tasks' },
      { name: 'REPORT_VIEW', description: 'Can view reports' },
      { name: 'USER_MANAGE', description: 'Can manage users' },
      { name: 'SUBSCRIPTION_MANAGE', description: 'Can manage subscriptions' },
    ];

    const dbPermissions = await Promise.all(
      permissions.map(p => Permission.findOrCreate({ where: { name: p.name }, defaults: p }))
    );

    // 2. Create System Roles
    const [superAdminRole] = await Role.findOrCreate({ where: { name: 'SUPER_ADMIN' }, defaults: { name: 'SUPER_ADMIN', isSystemRole: true } });
    const [adminRole] = await Role.findOrCreate({ where: { name: 'ENTERPRISE_ADMIN' }, defaults: { name: 'ENTERPRISE_ADMIN', isSystemRole: true } });
    const [managerRole] = await Role.findOrCreate({ where: { name: 'MANAGER' }, defaults: { name: 'MANAGER', isSystemRole: true } });
    const [employeeRole] = await Role.findOrCreate({ where: { name: 'EMPLOYEE' }, defaults: { name: 'EMPLOYEE', isSystemRole: true } });

    // 3. Assign Permissions to Roles (Directly using RolePermission model for robustness)
    // Admin gets ALL
    const allPerm = await Permission.findOne({ where: { name: 'ALL' } });
    console.log(`[SEED] AdminRole ID: ${adminRole?.id}`);
    console.log(`[SEED] AllPerm ID: ${allPerm?.id}`);

    if (allPerm) {
      if (superAdminRole) {
          await sequelize.query(
            'INSERT OR IGNORE INTO role_permissions (role_id, permission_id) VALUES (?, ?)',
            { replacements: [superAdminRole.id, allPerm.id] }
          );
      }
      if (adminRole) {
          await sequelize.query(
            'INSERT OR IGNORE INTO role_permissions (role_id, permission_id) VALUES (?, ?)',
            { replacements: [adminRole.id, allPerm.id] }
          );
          console.log('[SEED] Admin permissions linked.');
      }
    }

    // Manager gets Task Create, Task Edit, Report View
    const managerPerms = await Permission.findAll({ 
      where: { name: ['TASK_CREATE', 'TASK_EDIT', 'REPORT_VIEW'] } 
    });
    for (const perm of managerPerms) {
      await sequelize.query(
        'INSERT OR IGNORE INTO role_permissions (role_id, permission_id) VALUES (?, ?)',
        { replacements: [managerRole.id, perm.id] }
      );
    }

    // Employee gets Task Edit (for status updates)
    const employeePerms = await Permission.findAll({ 
      where: { name: ['TASK_EDIT'] } 
    });
    for (const perm of employeePerms) {
      await sequelize.query(
        'INSERT OR IGNORE INTO role_permissions (role_id, permission_id) VALUES (?, ?)',
        { replacements: [employeeRole.id, perm.id] }
      );
    }

    // 4. Create Default Super Admin Account
    const { encrypt } = require('./utils/encryption');
    const bcrypt = require('bcryptjs');
    const crypto = require('crypto');
    
    const adminEmail = 'admin@antigravity.io';
    const adminPhone = '+919999999999';
    const emailHash = crypto.createHash('sha256').update(adminEmail).digest('hex');
    const phoneHash = crypto.createHash('sha256').update(adminPhone).digest('hex');
    const hashedPassword = await bcrypt.hash('Admin@123', 10);

    const { User, Organization } = require('./models');
    
    // Ensure Org
    const [org] = await Organization.findOrCreate({
      where: { slug: 'antigravity' },
      defaults: { name: 'Antigravity Systems' }
    });

    const [adminUser, created] = await User.findOrCreate({
      where: { emailHash: emailHash },
      defaults: {
        name: 'Super Admin',
        email: encrypt(adminEmail),
        emailHash: emailHash,
        phone: encrypt(adminPhone),
        phoneHash: phoneHash,
        password: hashedPassword,
        roleId: superAdminRole.id,
        organizationId: org.id,
        isActive: true
      }
    });

    if (created) {
      console.log(`[SEED] Default Super Admin created: ${adminEmail} / Admin@123`);
    }

    console.log('Database seeded successfully.');
  } catch (error) {
    console.error('Seeding Error:', error);
  }
};

module.exports = seedDB;
