const axios = require('axios');

const BASE_URL = 'http://localhost:5000/api';

// Helper to login via Dev Bypass
async function login(phone, role, organizationName = '') {
    try {
        const res = await axios.post(`${BASE_URL}/auth/login`, {
            phone,
            role,
            organizationName
        });
        return res.data;
    } catch (e) {
        console.error(`Login failed for ${role}:`, e.response?.data || e.message);
        return null;
    }
}

async function testEmployeeFlow(token) {
    console.log('\n--- Testing Employee Flow ---');
    const headers = { Authorization: `Bearer ${token}` };

    // 1. Punch In
    try {
        const punchIn = await axios.post(`${BASE_URL}/attendance/punch-in`, {
            latitude: 12.9716,
            longitude: 77.5946,
            address: 'Bangalore, India'
        }, { headers });
        console.log('✅ Punch In Successful');
    } catch (e) { console.error('❌ Punch In Failed:', e.response?.data); }

    // 2. Start Task Timer
    let taskId;
    try {
        // Fetch tasks first
        const tasks = await axios.get(`${BASE_URL}/tasks`, { headers });
        if (tasks.data.data.length > 0) {
            taskId = tasks.data.data[0].id;
            await axios.post(`${BASE_URL}/time-logs/start`, { taskId }, { headers });
            console.log('✅ Task Timer Started');
        } else {
            console.log('⚠️ No tasks found for employee to start.');
        }
    } catch (e) { console.error('❌ Task Timer Start Failed:', e.response?.data); }

    // 3. Stop Task Timer
    if (taskId) {
        try {
            await axios.put(`${BASE_URL}/time-logs/stop`, {}, { headers });
            console.log('✅ Task Timer Stopped');
        } catch (e) { console.error('❌ Task Timer Stop Failed:', e.response?.data); }
    }

    // 4. Submit DWR
    try {
        await axios.post(`${BASE_URL}/reports`, {
            notes: 'Completed the first phase of backend streamlining.',
            totalHours: 4.5,
            tasksWorked: taskId ? [taskId] : []
        }, { headers });
        console.log('✅ DWR Submitted');
    } catch (e) { console.error('❌ DWR Submission Failed:', e.response?.data); }

    // 5. Punch Out
    try {
        await axios.post(`${BASE_URL}/attendance/punch-out`, {}, { headers });
        console.log('✅ Punch Out Successful');
    } catch (e) { console.error('❌ Punch Out Failed:', e.response?.data); }
}

async function testManagerFlow(token) {
    console.log('\n--- Testing Manager Flow ---');
    const headers = { Authorization: `Bearer ${token}` };

    // 1. View Team Status
    try {
        const team = await axios.get(`${BASE_URL}/users/status`, { headers });
        console.log(`✅ Team Monitoring: ${team.data.data.length} members found`);
    } catch (e) { console.error('❌ Team Monitoring Failed:', e.response?.data); }

    // 2. Create and Assign Task
    try {
        const users = await axios.get(`${BASE_URL}/users/team-members`, { headers });
        if (users.data.data.length > 0) {
            const assigneeId = users.data.data[0].id;
            const newTask = await axios.post(`${BASE_URL}/tasks`, {
                title: 'Clean up models',
                description: 'Remove Workspace associations',
                assignedTo: assigneeId,
                priority: 'High'
            }, { headers });
            console.log('✅ Task Assignment Successful');
        }
    } catch (e) { console.error('❌ Task Assignment Failed:', e.response?.data); }

    // 3. Review Reports
    try {
        const reports = await axios.get(`${BASE_URL}/reports/team`, { headers });
        console.log(`✅ Reports Review: ${reports.data.data.length} reports reviewed`);
    } catch (e) { console.error('❌ Reports Review Failed:', e.response?.data); }
}

async function testAdminFlow(token) {
    console.log('\n--- Testing Admin Flow ---');
    const headers = { Authorization: `Bearer ${token}` };

    // 1. Manage Organizations
    try {
        const orgs = await axios.get(`${BASE_URL}/organizations`, { headers });
        console.log(`✅ Org Management: ${orgs.data.data.length} organizations found`);
    } catch (e) { console.error('❌ Org Management Failed:', e.response?.data); }

    // 2. System Stats
    try {
        const users = await axios.get(`${BASE_URL}/users`, { headers });
        const tasks = await axios.get(`${BASE_URL}/tasks`, { headers });
        console.log(`✅ System Stats: ${users.data.data.length} Users, ${tasks.data.count} Tasks`);
    } catch (e) { console.error('❌ System Stats Failed:', e.response?.data); }
}

async function runTests() {
    console.log('🚀 Starting End-to-End Verification...');

    // Login for each role with the newly seeded phones
    const admData = await login('+910000000000', 'admin');
    const mgrData = await login('+911111111111', 'manager');
    const empData = await login('+912222222222', 'employee');

    if (empData) await testEmployeeFlow(empData.token);
    if (mgrData) await testManagerFlow(mgrData.token);
    if (admData) await testAdminFlow(admData.token);

    console.log('\n🏁 E2E Verification Finished.');
}

runTests();
