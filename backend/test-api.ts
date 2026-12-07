import axios from 'axios';

const API_BASE = 'http://localhost:3000/api';

interface TestResult {
  name: string;
  success: boolean;
  message: string;
  data?: any;
}

const results: TestResult[] = [];

async function testRegister() {
  console.log('\n🧪 Test 1: Register new user');
  console.log('=' .repeat(50));
  
  const testUser = {
    nama: 'Test User',
    email: 'testuser@camp.com',
    password: 'password123',
    no_hp: '081234567891',
    alamat: 'Jl. Test No. 123',
  };
  
  console.log('Request:', JSON.stringify(testUser, null, 2));
  
  try {
    const response = await axios.post(`${API_BASE}/auth/register`, testUser);
    console.log('✅ Status:', response.status);
    console.log('Response:', JSON.stringify(response.data, null, 2));
    
    results.push({
      name: 'Register',
      success: true,
      message: 'User registered successfully',
      data: response.data,
    });
    
    return response.data.data.token;
  } catch (error: any) {
    console.log('❌ Error:', error.response?.data || error.message);
    results.push({
      name: 'Register',
      success: false,
      message: error.response?.data?.message || error.message,
    });
    return null;
  }
}

async function testLogin() {
  console.log('\n🧪 Test 2: Login with registered user');
  console.log('='.repeat(50));
  
  const credentials = {
    email: 'testuser@camp.com',
    password: 'password123',
  };
  
  console.log('Request:', JSON.stringify(credentials, null, 2));
  
  try {
    const response = await axios.post(`${API_BASE}/auth/login`, credentials);
    console.log('✅ Status:', response.status);
    console.log('Response:', JSON.stringify(response.data, null, 2));
    
    results.push({
      name: 'Login',
      success: true,
      message: 'Login successful',
      data: response.data,
    });
    
    return response.data.data.token;
  } catch (error: any) {
    console.log('❌ Error:', error.response?.data || error.message);
    results.push({
      name: 'Login',
      success: false,
      message: error.response?.data?.message || error.message,
    });
    return null;
  }
}

async function testLoginAdmin() {
  console.log('\n🧪 Test 3: Login with admin account');
  console.log('='.repeat(50));
  
  const credentials = {
    email: 'admin@camp.com',
    password: 'admin123',
  };
  
  console.log('Request:', JSON.stringify(credentials, null, 2));
  
  try {
    const response = await axios.post(`${API_BASE}/auth/login`, credentials);
    console.log('✅ Status:', response.status);
    console.log('Response:', JSON.stringify(response.data, null, 2));
    
    results.push({
      name: 'Login Admin',
      success: true,
      message: 'Admin login successful',
      data: response.data,
    });
    
    return response.data.data.token;
  } catch (error: any) {
    console.log('❌ Error:', error.response?.data || error.message);
    results.push({
      name: 'Login Admin',
      success: false,
      message: error.response?.data?.message || error.message,
    });
    return null;
  }
}

async function testGetProfile(token: string) {
  console.log('\n🧪 Test 4: Get user profile with token');
  console.log('='.repeat(50));
  
  try {
    const response = await axios.get(`${API_BASE}/auth/me`, {
      headers: {
        Authorization: `Bearer ${token}`,
      },
    });
    console.log('✅ Status:', response.status);
    console.log('Response:', JSON.stringify(response.data, null, 2));
    
    results.push({
      name: 'Get Profile',
      success: true,
      message: 'Profile retrieved successfully',
      data: response.data,
    });
  } catch (error: any) {
    console.log('❌ Error:', error.response?.data || error.message);
    results.push({
      name: 'Get Profile',
      success: false,
      message: error.response?.data?.message || error.message,
    });
  }
}

async function testInvalidLogin() {
  console.log('\n🧪 Test 5: Login with wrong password (should fail)');
  console.log('='.repeat(50));
  
  const credentials = {
    email: 'testuser@camp.com',
    password: 'wrongpassword',
  };
  
  try {
    const response = await axios.post(`${API_BASE}/auth/login`, credentials);
    console.log('❌ This should have failed!');
    results.push({
      name: 'Invalid Login',
      success: false,
      message: 'Security issue: invalid login succeeded',
    });
  } catch (error: any) {
    if (error.response?.status === 401) {
      console.log('✅ Correctly rejected: ', error.response.data.message);
      results.push({
        name: 'Invalid Login',
        success: true,
        message: 'Validation working correctly',
      });
    } else {
      console.log('❌ Unexpected error:', error.response?.data || error.message);
      results.push({
        name: 'Invalid Login',
        success: false,
        message: 'Unexpected error response',
      });
    }
  }
}

async function runTests() {
  console.log('\n🚀 Starting API Tests');
  console.log('='.repeat(50));
  
  // Test 1: Register
  const registerToken = await testRegister();
  
  // Test 2: Login
  const loginToken = await testLogin();
  
  // Test 3: Admin Login
  const adminToken = await testLoginAdmin();
  
  // Test 4: Get Profile
  if (loginToken) {
    await testGetProfile(loginToken);
  }
  
  // Test 5: Invalid Login
  await testInvalidLogin();
  
  // Summary
  console.log('\n📊 Test Summary');
  console.log('='.repeat(50));
  
  const passed = results.filter(r => r.success).length;
  const total = results.length;
  
  results.forEach(result => {
    const icon = result.success ? '✅' : '❌';
    console.log(`${icon} ${result.name}: ${result.message}`);
  });
  
  console.log('\n' + '='.repeat(50));
  console.log(`Total: ${passed}/${total} tests passed`);
  
  if (passed === total) {
    console.log('🎉 All tests passed!');
  } else {
    console.log('⚠️  Some tests failed. Check the logs above.');
  }
}

runTests().catch(console.error);
