import pool from './src/config/database';
import fetch from 'node-fetch';

async function checkImageUrls() {
  try {
    const [rows] = await pool.query(
      'SELECT id, nama_alat, gambar FROM equipment ORDER BY id ASC'
    );
    
    console.log('\n🖼️  Checking all image URLs...\n');
    
    for (const item of rows as any[]) {
      try {
        const response = await fetch(item.gambar, { method: 'HEAD', timeout: 5000 });
        const status = response.status;
        const icon = status === 200 ? '✅' : '❌';
        console.log(`${icon} [${item.id}] ${item.nama_alat}`);
        if (status !== 200) {
          console.log(`   Status: ${status} - ${item.gambar}`);
        }
      } catch (error: any) {
        console.log(`❌ [${item.id}] ${item.nama_alat}`);
        console.log(`   Error: ${error.message}`);
        console.log(`   URL: ${item.gambar}`);
      }
    }
    
    process.exit(0);
  } catch (error) {
    console.error('Error:', error);
    process.exit(1);
  }
}

checkImageUrls();
