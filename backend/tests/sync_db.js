const { sequelize } = require('./models');

async function sync() {
  try {
    await sequelize.sync({ force: true });
    console.log('Database tables synced successfully!');
    process.exit(0);
  } catch (error) {
    console.error('Error syncing tables:', error);
    process.exit(1);
  }
}

sync();
