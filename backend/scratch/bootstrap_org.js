const { User, Role, Organization, Workspace } = require('../models');
const { v4: uuidv4 } = require('uuid');

async function bootstrap() {
  try {
    console.log('--- STARTING BOOTSTRAP ---');

    // 1. Cleanup Duplicates & Old Formats
    const adminPhone = '+919999999999';
    const managerPhone = '+918888888888';
    const adminPhoneRaw = '9999999999';
    const managerPhoneRaw = '8888888888';

    console.log('Cleaning up old records...');
    await User.destroy({ where: { phone: [adminPhone, managerPhone, adminPhoneRaw, managerPhoneRaw] } });

    // 2. Create Demo Organization
    const [org] = await Organization.findOrCreate({
      where: { name: 'Enterprise Corp' },
      defaults: {
        slug: 'enterprise-corp',
        subscriptionPlan: 'Business',
        settings: {}
      }
    });
    console.log('Organization:', org.name, '(', org.id, ')');

    // 3. Create Default Workspace
    const [workspace] = await Workspace.findOrCreate({
      where: { name: 'Main Office', organizationId: org.id },
      defaults: {
        isDefault: true,
        latitude: 17.4483, // Hyderabad Hitech City
        longitude: 78.3915
      }
    });

    if (workspace.latitude !== 17.4483) {
      await workspace.update({ latitude: 17.4483, longitude: 78.3915 });
    }
    console.log('Workspace:', workspace.name, 'Coordinates:', workspace.latitude, workspace.longitude);

    // 4. Find Roles
    const adminRole = await Role.findOne({ where: { name: 'ENTERPRISE_ADMIN' } });
    const managerRole = await Role.findOne({ where: { name: 'MANAGER' } });

    if (!adminRole || !managerRole) {
      throw new Error('Roles not found! Please run seeders first.');
    }

    // 5. Create Fresh Users with correct roles
    await User.create({
      phone: adminPhone,
      name: 'Super Admin',
      organizationId: org.id,
      roleId: adminRole.id
    });
    console.log('Created Admin User:', adminPhone);

    await User.create({
      phone: managerPhone,
      name: 'Enterprise Manager',
      organizationId: org.id,
      roleId: managerRole.id
    });
    console.log('Created Manager User:', managerPhone);

    console.log('--- BOOTSTRAP COMPLETE ---');
    process.exit(0);
  } catch (error) {
    console.error('Bootstrap Error:', error);
    process.exit(1);
  }
}

bootstrap();
