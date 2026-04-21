const { User, Role } = require('./models');
const { decrypt } = require('./utils/encryption');

async function check() {
  try {
    const users = await User.findAll({ include: [{ model: Role, as: 'userRole' }] });
    console.log(`Total users: ${users.length}`);
    for (const u of users) {
      console.log(`- ID: ${u.id}, Name: ${u.name}, Phone: ${decrypt(u.phone)}, Hash: ${u.phoneHash}, Role: ${u.userRole?.name}`);
    }
  } catch (e) {
    console.error('Check failed:', e.message);
  }
  process.exit();
}
check();
