require('dotenv').config();
const { User, Role, Organization, Permission } = require('./models');
const { decrypt } = require('./utils/encryption');

async function debug() {
  try {
    const roles = await Role.findAll();
    console.log('Roles in DB:');
    roles.forEach(r => console.log(`- ${r.name} (ID: ${r.id})`));

    const users = await User.findAll({ include: [{ model: Role, as: 'userRole' }] });
    console.log(`Users in DB: ${users.length}`);
    for (const u of users) {
      console.log(`- Name: ${u.name}, Phone: ${decrypt(u.phone)}, Role: ${u.userRole?.name}, PasswordSet: ${!!u.password}`);
    }
  } catch (e) {
    console.error('Debug failed:', e);
  }
  process.exit();
}
debug();
