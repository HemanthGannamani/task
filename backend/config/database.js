const { Sequelize } = require('sequelize');

const sequelize = (process.env.DB_DIALECT || 'mysql') === 'sqlite' 
  ? new Sequelize({
      dialect: 'sqlite',
      storage: process.env.DB_STORAGE || './data/database.sqlite',
      logging: false,
      define: {
        timestamps: true,
        underscored: true
      }
    })
  : new Sequelize({
      database: process.env.DB_NAME,
      username: process.env.DB_USER,
      password: process.env.DB_PASS,
      host: process.env.DB_HOST,
      dialect: process.env.DB_DIALECT || 'mysql',
      logging: false,
      pool: {
        max: 5,
        min: 0,
        acquire: 30000,
        idle: 10000
      },
      define: {
        timestamps: true,
        underscored: true
      }
    });

module.exports = sequelize;
