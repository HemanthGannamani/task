const axios = require('axios');

const BASE_URL = 'http://localhost:6050/api';
let token = '';
let taskId = '';

async function runTests() {
  console.log('--- STARTING E2E FEATURE VERIFICATION ---');

  try {
    // 1. Auth: Login
    console.log('1. Testing Auth... ');
    const loginRes = await axios.post(`${BASE_URL}/auth/login`, {
      phone: '9876543210',
      name: 'Test user',
      role: 'admin'
    });
    token = loginRes.data.token;
    console.log('   ✅ Login Success! Token generated.');

    const headers = { Authorization: `Bearer ${token}` };

    // 2. Attendance: Punch In
    try {
      console.log('2. Testing Attendance... ');
      await axios.post(`${BASE_URL}/attendance/punch-in`, {
        location: 'Office'
      }, { headers });
      console.log('   ✅ Punch-in Success!');
    } catch (e) {
      if (e.response && e.response.data.message === 'Already punched in for today') {
        console.log('   ✅ Punch-in SKIPPED (Already exists).');
      } else {
        throw e;
      }
    }

    // 3. Task: Create Task
    console.log('3. Testing Task Creation... ');
    const taskRes = await axios.post(`${BASE_URL}/tasks`, {
      title: 'E2E Test task',
      description: 'Testing the entire flow',
      priority: 'High',
      type: 'Tech',
      estimatedTime: 60
    }, { headers });
    
    if (!taskRes.data.data || !taskRes.data.data.id) {
        throw new Error('Task creation returned invalid data: ' + JSON.stringify(taskRes.data));
    }
    
    taskId = taskRes.data.data.id;
    console.log('   ✅ Task Created! ID:', taskId);

    // 4. Timer: Start session
    console.log('4. Testing Timer Start for ID:', taskId);
    const startRes = await axios.post(`${BASE_URL}/time-logs/start`, { taskId }, { headers });
    console.log('   ✅ Timer Started.');

    // 5. Timer: Stop session (Wait a second)
    console.log('5. Testing Timer Stop... ');
    await new Promise(r => setTimeout(r, 1000));
    await axios.put(`${BASE_URL}/time-logs/stop`, { taskId }, { headers });
    console.log('   ✅ Timer Stopped.');

    // 6. Reports: Submit DWR
    console.log('6. Testing DWR Submission... ');
    await axios.post(`${BASE_URL}/reports`, {
      summary: 'Completed test task',
      issues: 'No issues found during E2E'
    }, { headers });
    console.log('   ✅ DWR Submitted.');

    // 7. Analytics: Check summary
    console.log('7. Testing Analytics... ');
    const statsRes = await axios.get(`${BASE_URL}/analytics/me`, { headers });
    console.log('   ✅ Analytics fetched! Streak:', statsRes.data.data.engagement.streak);

    console.log('\n✅ ALL CORE FEATURES VERIFIED END-TO-END!');
    process.exit(0);
  } catch (error) {
    console.error('\n❌ E2E VERIFICATION FAILED!');
    if (error.response) {
      console.error('Error Details:', error.response.status, error.response.data);
    } else {
      console.error('Error Details:', error.message);
    }
    process.exit(1);
  }
}

runTests();
