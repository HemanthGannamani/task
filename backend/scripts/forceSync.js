const sequelize = require('./config/database');
const { User, Role, Organization, Workspace, Permission, RolePermission } = require('./models');

async function fixSchema() {
  try {
    console.log('--- Database Schema Fix Initiated ---');
    
    // Force a full re-sync (will drop and recreate all tables)
    // This is safe since it's local development and we need a clean start.
    await sequelize.sync({ force: true });
    console.log('Success: All tables dropped and recreated with correct schema.');

    // Manually run seeding
    const seedDB = require('./seeders');
    await seedDB();
    console.log('Success: Database re-seeded.');

    const qi = sequelize.getQueryInterface();
    const cols = await qi.describeTable('users');
    console.log('Verified Columns:', Object.keys(cols));
    
    process.exit(0);
  } catch (error) {
    console.error('Schema Fix Failed:', error);
    process.exit(1);
  }
}

fixSchema();
