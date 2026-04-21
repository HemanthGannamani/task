require('dotenv').config();
const { User, Role, Organization, sequelize } = require('./models');
const { encrypt } = require('./utils/encryption');
const crypto = require('crypto');

async function manualSeed() {
  try {
    await sequelize.authenticate();
    console.log('Database connected.');

    // 1. Ensure Super Admin Role exists
    const [saRole] = await Role.findOrCreate({
      where: { name: 'super_admin' },
      defaults: { description: 'Global System Administrator' }
    });
    console.log('Super Admin Role ready:', saRole.id);

    // 2. Ensure Organization exists
    const [org] = await Organization.findOrCreate({
      where: { slug: 'antigravity' },
      defaults: { name: 'Antigravity Systems' }
    });
    console.log('Organization ready:', org.id);

    // 3. Create Super Admin User
    const phone = '+919999999999';
    const phoneHash = crypto.createHash('sha256').update(phone).digest('hex');
    
    const [user, created] = await User.findOrCreate({
      where: { phoneHash: phoneHash },
      defaults: {
        phone: encrypt(phone),
        name: 'Super Admin',
        roleId: saRole.id,
        organizationId: org.id,
        isActive: true,
        phoneHash: phoneHash
      }
    });

    if (created) {
      console.log('Super Admin created successfully!');
    } else {
      console.log('Super Admin already exists.');
    }

  } catch (error) {
    console.error('Manual seed failed:', error);
  } finally {
    process.exit();
  }
}

manualSeed();
