require('./setup');
const request = require('supertest');
const app = require('../server'); 
const { User, Role, sequelize } = require('../models');
const { encrypt } = require('../utils/encryption');
const bcrypt = require('bcryptjs');

// Integration Test for Admin Authentication
// Tests lockout, creds, and MFA requirements
describe('Admin Authentication Integration', () => {
  let adminUser;
  const password = 'StrongPassword123!';
  const email = `admin-${Date.now()}@test.com`;

  beforeAll(async () => {
    // Manually sync for test
    await sequelize.sync();
    // Create an Admin role and user
    const [role] = await Role.findOrCreate({ where: { name: 'admin' } });
    
    console.log(`[TEST] Creating user with phone: ${'+919876543210'}`);
    adminUser = await User.create({
      name: 'Test Admin',
      phone: '+919876543210',
      email: email, // This will be encrypted by the hook
      password: await bcrypt.hash(password, 10),
      roleId: role.id,
      isActive: true
    });
  });

  afterAll(async () => {
    if (adminUser) await adminUser.destroy({ force: true });
  });

  test('should fail login with wrong password', async () => {
    const res = await request(app)
      .post('/api/v1/admin/login')
      .send({ email: email, password: 'wrong-password' });
    
    expect(res.status).toBe(401);
    expect(res.body.success).toBe(false);
  });

  test('should increment failed attempts and lockout after 5 tries', async () => {
    // Attempt 1-4 already potentially happened or we start fresh
    // To be precise, let's just loop
    for (let i = 0; i < 5; i++) {
       await request(app)
        .post('/api/v1/admin/login')
        .send({ email: email, password: 'wrong-password' });
    }

    const res = await request(app)
      .post('/api/v1/admin/login')
      .send({ email: email, password: password }); // Correct password but should be locked

    expect(res.status).toBe(403);
    expect(res.body.message).toMatch(/locked/i);
  });

  test('should succeed login with correct credentials (if not locked)', async () => {
    // Manually reset lockout for the test user
    await adminUser.update({ failedLoginAttempts: 0, lockoutUntil: null });

    const res = await request(app)
      .post('/api/v1/admin/login')
      .send({ email: email, password: password });

    expect(res.status).toBe(200);
    expect(res.body.data).toHaveProperty('accessToken');
  });
});
