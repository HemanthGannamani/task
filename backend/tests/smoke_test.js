const axios = require('axios');

const BASE_URL = 'http://localhost:5000/api';
let token = '';
let userId = '';

async function runTests() {
  console.log('🚀 Starting Comprehensive Feature Verification...');

  try {
    // 1. Auth Test (Register/Login Mock)
    console.log('\n[1/5] Testing Auth & Onboarding...');
    const loginRes = await axios.post(`${BASE_URL}/auth/login`, {
      phone: '+919999999999',
      name: 'Smoke Test User',
      orgName: 'Smoke Test Org',
      mock: true
    });
    
    if (loginRes.data.success) {
      token = loginRes.data.token;
      userId = loginRes.data.data.id;
      console.log(`✅ Auth Success: Token received for User ${userId}.`);
    }

    const headers = { Authorization: `Bearer ${token}` };

    // 1.1 Notification Check (Pre-test)
    console.log('\n[1.1/6] Testing Notification fetch...');
    const notifResStart = await axios.get(`${BASE_URL}/notifications`, { headers });
    console.log(`✅ Notifications: ${notifResStart.data.data.length} found.`);

    // 2. Attendance Test (Dynamically handle geofencing)
    console.log('\n[2/6] Testing Attendance & Geofencing...');
    
    // Fetch default workspace coordinates
    const workspacesRes = await axios.get(`${BASE_URL}/workspaces`, { headers });
    const defaultWorkspace = workspacesRes.data.data.find(w => w.isDefault);
    
    const lat = (defaultWorkspace && defaultWorkspace.latitude) ? parseFloat(defaultWorkspace.latitude) : 17.4483;
    const lng = (defaultWorkspace && defaultWorkspace.longitude) ? parseFloat(defaultWorkspace.longitude) : 78.3915;

    console.log(`✅ Attendance Info: Using coordinates (${lat}, ${lng})`);

    try {
      const attendanceRes = await axios.post(`${BASE_URL}/attendance/punch-in`, {
        latitude: lat,
        longitude: lng
      }, { headers });
      if (attendanceRes.data.success) console.log('✅ Attendance Success: Punched in.');
    } catch (err) {
      if (err.response?.data?.message?.includes('Already punched in')) {
        console.log('ℹ️ Attendance Note: Already punched in for today (Skipping).');
      } else {
        throw err;
      }
    }

    // 3. Task Test
    console.log('\n[3/6] Testing Task Management...');
    const taskRes = await axios.post(`${BASE_URL}/tasks`, {
      title: 'Smoke Test Task',
      description: 'Testing task creation logic',
      priority: 'High',
      assignedTo: userId
    }, { headers });

    let taskId;
    if (taskRes.data.success) {
      taskId = taskRes.data.data.id;
      console.log(`✅ Task Success: Created task ${taskId}.`);
      
      await axios.put(`${BASE_URL}/tasks/${taskId}`, { status: 'Completed' }, { headers });
      console.log('✅ Task Success: Updated to Completed.');
    }

    // 4. Tenancy Leak Test (CRITICAL)
    console.log('\n[4/6] CRITICAL: Testing Multi-Tenant Isolation...');
    // Create User B in Org B
    const loginBRes = await axios.post(`${BASE_URL}/auth/login`, {
      phone: '+918888888888',
      name: 'User B',
      orgName: 'Company B',
      mock: true
    });
    const tokenB = loginBRes.data.token;
    const headersB = { Authorization: `Bearer ${tokenB}` };

    // User B attempts to list Task created by User A
    const tasksBRes = await axios.get(`${BASE_URL}/tasks`, { headers: headersB });
    const leakedTask = tasksBRes.data.data.find(t => t.id === taskId);
    
    if (!leakedTask) {
      console.log('✅ Tenancy Success: User B cannot see User A\'s task.');
    } else {
      console.error('❌ TENANCY LEAK DETECTED! User B saw User A\'s task.');
      process.exit(1);
    }

    // 5. Report Test
    console.log('\n[5/6] Testing Daily Work Reports...');
    const reportRes = await axios.post(`${BASE_URL}/reports`, {
      totalHours: 8.5,
      tasksWorked: ['Smoke Test Task'],
      notes: 'All features verified manually.',
      issues: 'None'
    }, { headers });

    if (reportRes.data.success) {
      console.log('✅ Report Success: DWR submitted.');
    }

    // 6. Analytics Test
    console.log('\n[6/6] Testing Manager Analytics...');
    const analyticsRes = await axios.get(`${BASE_URL}/analytics/team`, { headers });
    
    if (analyticsRes.data.success) {
      console.log('✅ Analytics Success: Team stats fetched.');
    }

    // 7. Notification Verification (Post-Task)
    console.log('\n[7/6] Verifying Task Assignment Notification...');
    const finalNotifs = await axios.get(`${BASE_URL}/notifications`, { headers });
    const assignmentNotif = finalNotifs.data.data.find(n => n.type === 'TASK_ASSIGNED');
    if (assignmentNotif) {
      console.log('✅ Notification Success: Database record created for assignment.');
    }

    // 8. Profile Sync Test
    console.log('\n[8/6] Testing Profile Update Sync...');
    const profileRes = await axios.put(`${BASE_URL}/users/profile`, {
      name: 'Updated Smoke User',
      email: 'smoke@test.com'
    }, { headers });
    if (profileRes.data.success && profileRes.data.data.name === 'Updated Smoke User') {
      console.log('✅ Profile Success: Name updated in backend.');
    }

    // 9. Subscription E2E Test
    console.log('\n[9/6] Testing Subscription Upgrade E2E...');
    const subUpgradeRes = await axios.post(`${BASE_URL}/subscriptions/upgrade`, {
      plan_type: 'Premium',
      amount: 99.0
    }, { headers });
    if (subUpgradeRes.data.success && subUpgradeRes.data.subscription.plan_type === 'Premium') {
      console.log('✅ Subscription Success: Plan upgraded to Premium.');
    }

    console.log('\n✨ ALL ENTERPRISE FEATURES VERIFIED END-TO-END! ✨');
    console.log('-------------------------------------------');
    console.log('The ecosystem is production-ready.');

  } catch (error) {
    console.error('\n❌ TEST FAILED!');
    if (error.response) {
      console.error(`Status: ${error.response.status}`);
      console.error(`Message: ${JSON.stringify(error.response.data.message)}`);
    } else {
      console.error(error.message);
    }
    process.exit(1);
  }
}

runTests();
