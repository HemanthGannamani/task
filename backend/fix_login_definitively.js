require('dotenv').config();
const { User, Role, sequelize } = require('./models');
const bcrypt = require('bcryptjs');

async function fix() {
  try {
    console.log('--- Cleaning Up Roles & Admin User ---');
    
    // 1. Ensure SUPER_ADMIN role exists (Uppercase)
    const [saRole] = await Role.findOrCreate({
      where: { name: 'SUPER_ADMIN' },
      defaults: { isSystemRole: true }
    });
    console.log(`Standard Role ID (SUPER_ADMIN): ${saRole.id}`);

    // 2. Remove any lowercase duplicates if they exist (to avoid confusion)
    await Role.destroy({ where: { name: 'super_admin' } });

    // 3. Find/Fix the Super Admin User
    const users = await User.findAll();
    for (const user of users) {
      if (user.name === 'Super Admin' || user.phoneHash) {
         user.roleId = saRole.id;
         user.password = await bcrypt.hash('Admin@123', 10);
         user.isActive = true;
         await user.save();
         console.log(`Updated user ${user.name} with Role: SUPER_ADMIN and Password: Admin@123`);
      }
    }

    console.log('--- Fix Complete ---');
  } catch (e) {
    console.error('Fix failed:', e);
  }
  process.exit();
}
fix();
