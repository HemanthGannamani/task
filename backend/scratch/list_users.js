const { User, Role, Organization } = require('../models');

async function check() {
  try {
    const users = await User.findAll({
      include: [
        { model: Role, as: 'userRole' },
        { model: Organization, as: 'organization' }
      ]
    });
    
    console.log('--- User Status ---');
    users.forEach(u => {
      console.log(`User: ${u.name} (${u.phone})`);
      console.log(`Role: ${u.userRole ? u.userRole.name : 'NONE'}`);
      console.log(`Org: ${u.organization ? u.organization.name : 'NONE'}`);
      console.log('---');
    });
    process.exit(0);
  } catch (err) {
    console.error(err);
    process.exit(1);
  }
}

check();
