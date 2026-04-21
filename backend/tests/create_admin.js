const { User } = require('./models');

async function createAdmin() {
  try {
    const adminPhone = '+919999999999';
    const adminName = 'Super Admin';
    
    let user = await User.findOne({ where: { phone: adminPhone } });
    
    if (user) {
      user.role = 'admin';
      await user.save();
      console.log('User already exists. Updated role to admin.');
    } else {
      user = await User.create({
        phone: adminPhone,
        name: adminName,
        role: 'admin'
      });
      console.log('Super Admin created successfully!');
    }
    
    console.log('Phone:', adminPhone);
    console.log('Name:', adminName);
    process.exit(0);
  } catch (error) {
    console.error('Error creating admin:', error);
    process.exit(1);
  }
}

createAdmin();
