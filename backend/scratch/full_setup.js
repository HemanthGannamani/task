const { User, Role, Organization, Workspace, Permission, RolePermission } = require('../models');
const seedDB = require('../seeders');

async function fullSetup() {
  const maxRetries = 10;
  let retryCount = 0;

  while (retryCount < maxRetries) {
    try {
      console.log(`--- STARTING FULL SETUP (Attempt ${retryCount + 1}) ---`);

      // 1. Seed Roles & Permissions
      await seedDB();
      console.log('Roles & Permissions Seeded.');

      // 2. Create Demo Organization
      const [org] = await Organization.findOrCreate({
        where: { name: 'Enterprise Corp' },
        defaults: {
          slug: 'enterprise-corp',
          subscriptionPlan: 'Business',
          settings: {}
        }
      });
      console.log('Organization:', org.name);

      // 3. Create Default Workspace
      const [workspace] = await Workspace.findOrCreate({
        where: { name: 'Main Office', organizationId: org.id },
        defaults: { isDefault: true }
      });
      console.log('Workspace:', workspace.name);

      // 4. Update Users
      const adminRole = await Role.findOne({ where: { name: 'ENTERPRISE_ADMIN' } });
      const managerRole = await Role.findOne({ where: { name: 'MANAGER' } });

      if (!adminRole || !managerRole) throw new Error('Seeding failed - roles missing');

      await User.update(
        { organizationId: org.id, roleId: adminRole.id },
        { where: { phone: '+919999999999' } }
      );
      await User.update(
        { organizationId: org.id, roleId: managerRole.id },
        { where: { phone: '+918888888888' } }
      );
      
      console.log('Users Updated.');
      console.log('--- SETUP COMPLETE ---');
      process.exit(0);
    } catch (error) {
      if (error.message.includes('locked') || error.message.includes('BUSY')) {
        console.warn('Database locked, retrying in 2s...');
        retryCount++;
        await new Promise(resolve => setTimeout(resolve, 2000));
      } else {
        console.error('Setup Error:', error);
        process.exit(1);
      }
    }
  }
  console.error('Max retries reached. Database remains locked.');
  process.exit(1);
}

fullSetup();
