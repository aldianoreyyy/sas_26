import axios from 'axios';

const BASE_URL = 'http://localhost:3000';

async function testEndpoints() {
  console.log('🧪 Testing CAMPRENT Backend Endpoints\n');
  
  try {
    // 1. Health Check
    console.log('1️⃣ Testing Health Check...');
    const health = await axios.get(`${BASE_URL}/`);
    console.log('   ✅', health.data.message);
    console.log('');

    // 2. Login
    console.log('2️⃣ Testing Login...');
    const login = await axios.post(`${BASE_URL}/api/auth/login`, {
      email: 'john.doe@camp.com',
      password: 'secure123'
    });
    const token = login.data.data.token;
    console.log('   ✅ Login successful');
    console.log('   📝 Token:', token.substring(0, 30) + '...');
    console.log('');

    // 3. Get Categories
    console.log('3️⃣ Testing Get Categories...');
    const categories = await axios.get(`${BASE_URL}/api/categories`);
    console.log(`   ✅ ${categories.data.data.length} categories found`);
    categories.data.data.forEach((cat: any) => {
      console.log(`      - ${cat.nama_kategori} (ID: ${cat.id})`);
    });
    console.log('');

    // 4. Get Equipment
    console.log('4️⃣ Testing Get Equipment...');
    const equipment = await axios.get(`${BASE_URL}/api/equipment`);
    console.log(`   ✅ ${equipment.data.data.length} equipment items found`);
    console.log(`   📸 Sample images:`);
    equipment.data.data.slice(0, 3).forEach((item: any) => {
      console.log(`      - ${item.nama_alat}`);
      console.log(`        ${item.gambar}`);
    });
    console.log('');

    // 5. Image Proxy
    console.log('5️⃣ Testing Image Proxy...');
    const imageUrl = equipment.data.data[0].gambar;
    const proxyUrl = `${BASE_URL}/api/image-proxy?url=${encodeURIComponent(imageUrl)}`;
    const image = await axios.get(proxyUrl, { responseType: 'arraybuffer' });
    console.log(`   ✅ Image loaded: ${image.data.byteLength} bytes`);
    console.log(`   📷 Content-Type: ${image.headers['content-type']}`);
    console.log('');

    // 6. Get Profile (with token)
    console.log('6️⃣ Testing Get Profile (Protected)...');
    try {
      const profile = await axios.get(`${BASE_URL}/api/auth/profile`, {
        headers: { Authorization: `Bearer ${token}` }
      });
      console.log('   ✅ Profile retrieved');
      console.log(`   👤 Name: ${profile.data.data.nama}`);
      console.log(`   📧 Email: ${profile.data.data.email}`);
    } catch (err: any) {
      if (err.response?.status === 404) {
        console.log('   ⚠️  GET /auth/profile not implemented yet (expected)');
      } else {
        throw err;
      }
    }
    console.log('');

    // 7. Summary
    console.log('═══════════════════════════════════════');
    console.log('✅ All Core Endpoints Working!');
    console.log('═══════════════════════════════════════');
    console.log('Backend Status: 🟢 OPERATIONAL');
    console.log(`Equipment Count: ${equipment.data.data.length}`);
    console.log(`Categories: ${categories.data.data.length}`);
    console.log('Image Proxy: ✅ Working');
    console.log('Authentication: ✅ Working');
    console.log('═══════════════════════════════════════');

  } catch (error: any) {
    console.error('❌ Error:', error.response?.data || error.message);
    process.exit(1);
  }
}

testEndpoints();
