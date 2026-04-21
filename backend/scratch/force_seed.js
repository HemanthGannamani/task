const sequelize = require('../config/database');
const { User, Role, Organization, Workspace } = require('../models');
const seedDB = require('../seeders');

async function forceSeed() {
  try {
    console.log('--- FORCE SEED START ---');
    
    // Set busy timeout to 30 seconds
    await sequelize.query('PRAGMA busy_timeout = 30000');
    
    // 1. Seed Roles
    await seedDB();
    console.log('Roles seeded.');

    // 2. Bootstrap Org
    const [org] = await Organization.findOrCreate({
      where: { name: 'Enterprise Corp' },
      defaults: {
        slug: 'enterprise-corp',
        subscriptionPlan: 'Business',
        settings: {}
      }
    });

    const adminRole = await Role.findOne({ where: { name: 'ENTERPRISE_ADMIN' } });
    const managerRole = await Role.findOne({ where: { name: 'MANAGER' } });

    await User.update(
      { organizationId: org.id, roleId: adminRole.id },
      { where: { phone: '+919999999999' } }
    );
    
    await User.update(
      { organizationId: org.id, roleId: managerRole.id },
      { where: { phone: '+918888888888' } }
    );

    console.log('--- FORCE SEED COMPLETE ---');
    process.exit(0);
  } catch (error) {
    console.error('Force Seed Error:', error);
    process.exit(1);
  }
}

forceSeed();
