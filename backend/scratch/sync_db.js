const sequelize = require('../config/database');
require('../models');

async function sync() {
  try {
    console.log('Synchronizing database...');
    // This will add missing columns or tables
    await sequelize.sync({ alter: true });
    console.log('Database synchronized successfully.');
    process.exit(0);
  } catch (error) {
    console.error('Sync error:', error);
    process.exit(1);
  }
}

sync();
