const BaseRepository = require('./BaseRepository');
const { User } = require('../models');

class UserRepository extends BaseRepository {
  constructor() {
    super(User);
  }

  async findByUsername(username) {
    return await this.model.findOne({ where: { username } });
  }

  async findByEmail(email) {
    return await this.model.findOne({ where: { email } });
  }

  async findByPhone(phone) {
    return await this.model.findOne({ where: { phone } });
  }
}

module.exports = new UserRepository();
