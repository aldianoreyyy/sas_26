import axios from 'axios';

const API_BASE = 'http://localhost:3000/api';

async function testFinal() {
  console.log('\n🎯 Final API Test');
  console.log('='.repeat(60));
  
  let passed = 0;
  let total = 0;
  
  // Test 1: Register new customer
  console.log('\n1️⃣ Register new customer');
  console.log('-'.repeat(60));
  total++;
  
  const newCustomer = {
    nama: 'John Doe',
    email: 'john.doe@camp.com',
    password: 'secure123',
    no_hp: '08123456789',
    alamat: 'Jl. Camping No. 1',
  };
  
  try {
    const res = await axios.post(`${API_BASE}/auth/register`, newCustomer);
    console.log(`✅ PASSED - Status: ${res.status}`);
    console.log(`   Message: ${res.data.message}`);
    passed++;
  } catch (error: any) {
    if (error.response?.data?.message === 'Email sudah terdaftar') {
      console.log('⚠️  Email already registered (expected if running multiple times)');
      passed++;
    } else {
      console.log('❌ FAILED:', error.response?.data || error.message);
    }
  }
  
  // Test 2: Login as customer
  console.log('\n2️⃣ Login as customer');
  console.log('-'.repeat(60));
  total++;
  
  try {
    const res = await axios.post(`${API_BASE}/auth/login`, {
      email: 'john.doe@camp.com',
      password: 'secure123',
    });
    console.log(`✅ PASSED - Status: ${res.status}`);
    console.log(`   User: ${res.data.data.user.nama}`);
    console.log(`   Role: ${res.data.data.user.role}`);
    console.log(`   Token: ${res.data.data.token.substring(0, 30)}...`);
    
    const customerToken = res.data.data.token;
    passed++;
    
    // Test 3: Get customer profile
    console.log('\n3️⃣ Get customer profile with token');
    console.log('-'.repeat(60));
    total++;
    
    try {
      const profileRes = await axios.get(`${API_BASE}/auth/me`, {
        headers: { Authorization: `Bearer ${customerToken}` }
      });
      console.log(`✅ PASSED - Status: ${profileRes.status}`);
      console.log(`   ID: ${profileRes.data.data.id}`);
      console.log(`   Nama: ${profileRes.data.data.nama}`);
      console.log(`   Email: ${profileRes.data.data.email}`);
      passed++;
    } catch (error: any) {
      console.log('❌ FAILED:', error.response?.data || error.message);
    }
    
  } catch (error: any) {
    console.log('❌ FAILED:', error.response?.data || error.message);
  }
  
  // Test 4: Login as admin
  console.log('\n4️⃣ Login as admin');
  console.log('-'.repeat(60));
  total++;
  
  try {
    const res = await axios.post(`${API_BASE}/auth/login`, {
      email: 'admin@camp.com',
      password: 'admin123',
    });
    console.log(`✅ PASSED - Status: ${res.status}`);
    console.log(`   User: ${res.data.data.user.nama}`);
    console.log(`   Role: ${res.data.data.user.role}`);
    console.log(`   Token: ${res.data.data.token.substring(0, 30)}...`);
    
    const adminToken = res.data.data.token;
    passed++;
    
    // Test 5: Get admin profile
    console.log('\n5️⃣ Get admin profile with token');
    console.log('-'.repeat(60));
    total++;
    
    try {
      const profileRes = await axios.get(`${API_BASE}/auth/me`, {
        headers: { Authorization: `Bearer ${adminToken}` }
      });
      console.log(`✅ PASSED - Status: ${profileRes.status}`);
      console.log(`   ID: ${profileRes.data.data.id}`);
      console.log(`   Nama: ${profileRes.data.data.nama}`);
      console.log(`   Email: ${profileRes.data.data.email}`);
      console.log(`   Role: ${profileRes.data.data.role}`);
      passed++;
    } catch (error: any) {
      console.log('❌ FAILED:', error.response?.data || error.message);
    }
    
  } catch (error: any) {
    console.log('❌ FAILED:', error.response?.data || error.message);
  }
  
  // Test 6: Invalid login should fail
  console.log('\n6️⃣ Login with wrong password (should fail)');
  console.log('-'.repeat(60));
  total++;
  
  try {
    await axios.post(`${API_BASE}/auth/login`, {
      email: 'admin@camp.com',
      password: 'wrongpassword',
    });
    console.log('❌ FAILED: Login should have been rejected');
  } catch (error: any) {
    if (error.response?.status === 401) {
      console.log('✅ PASSED - Correctly rejected invalid credentials');
      console.log(`   Message: ${error.response.data.message}`);
      passed++;
    } else {
      console.log('❌ FAILED: Unexpected error', error.message);
    }
  }
  
  // Test 7: Unauthorized access should fail
  console.log('\n7️⃣ Access protected route without token (should fail)');
  console.log('-'.repeat(60));
  total++;
  
  try {
    await axios.get(`${API_BASE}/auth/me`);
    console.log('❌ FAILED: Should require authentication');
  } catch (error: any) {
    if (error.response?.status === 401) {
      console.log('✅ PASSED - Correctly requires authentication');
      console.log(`   Message: ${error.response.data.message}`);
      passed++;
    } else {
      console.log('❌ FAILED: Unexpected error', error.message);
    }
  }
  
  // Summary
  console.log('\n' + '='.repeat(60));
  console.log(`📊 RESULT: ${passed}/${total} tests passed`);
  console.log('='.repeat(60));
  
  if (passed === total) {
    console.log('\n🎉 ALL TESTS PASSED! Backend is working correctly!\n');
    console.log('✅ Register endpoint works');
    console.log('✅ Login endpoint works (customer & admin)');
    console.log('✅ Token authentication works');
    console.log('✅ Protected routes work');
    console.log('✅ Invalid credentials are rejected');
    console.log('✅ Unauthorized access is blocked\n');
  } else {
    console.log(`\n⚠️  ${total - passed} test(s) failed. Check the logs above.\n`);
  }
}

testFinal().catch(error => {
  console.error('\n❌ Fatal error:', error.message);
  process.exit(1);
});
