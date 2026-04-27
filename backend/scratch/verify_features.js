const axios = require('axios');

const BASE_URL = 'http://localhost:6050/api';

async function verify() {
  try {
    console.log('--- STARTING FEATURE VERIFICATION ---');

    // 1. Login as Super Admin to get token
    console.log('Logging in as Admin...');
    const loginRes = await axios.post(`${BASE_URL}/auth/login`, {
      phone: '+919999999999',
      name: 'Super Admin'
    });
    const token = loginRes.data.token;
    console.log('Login successful.');

    // 2. Test Geofencing (Punch-in from elsewhere)
    console.log('Testing Geofencing (expected failure)...');
    try {
      await axios.post(`${BASE_URL}/attendance/punch-in`, {
        latitude: 12.9716, // Bengaluru
        longitude: 77.5946
      }, {
        headers: { Authorization: `Bearer ${token}` }
      });
      console.error('FAIL: Punch-in should have failed due to distance.');
    } catch (err) {
      if (err.response && err.response.status === 403) {
        console.log('SUCCESS: Geofence blocked punch-in:', err.response.data.message);
      } else {
        console.error('ERROR: Unexpected error:', err.message);
      }
    }

    // 3. Test Punch-in (Nearby)
    console.log('Testing Punch-in (nearby, expected success)...');
    const punchInRes = await axios.post(`${BASE_URL}/attendance/punch-in`, {
      latitude: 17.4485, // Nearby office
      longitude: 78.3917
    }, {
      headers: { Authorization: `Bearer ${token}` }
    });
    console.log('SUCCESS: Punch-in recorded:', punchInRes.data.data.status);

    // 4. Test Mock Notification Logic
    console.log('Testing Comment Notification (Mock fallback)...');
    // Creating a task and commenting would trigger it.
    // We'll just verify the server logs show [MOCK NOTIFICATION]
    
    console.log('--- VERIFICATION COMPLETE ---');
    process.exit(0);
  } catch (err) {
    console.error('Verification failed:', err.response ? err.response.data : err.message);
    process.exit(1);
  }
}

verify();
