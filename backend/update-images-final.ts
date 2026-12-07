import mysql from 'mysql2/promise';
import dotenv from 'dotenv';

dotenv.config();

const imageMapping = [
  // TENDA (6 items)
  { id: 1, gambar: 'Cuplikan layar 2026-12-07 011747.png', nama: 'Tenda Dome 2 Orang' },
  { id: 2, gambar: 'image copy 20.png', nama: 'Tenda Tunnel 4 Orang' },
  { id: 3, gambar: 'image copy 22.png', nama: 'Tenda Camping Keluarga' },
  { id: 4, gambar: 'image copy 19.png', nama: 'Tenda Ultralight' },
  { id: 20, gambar: 'image copy 21.png', nama: 'Tenda Hammock' },
  { id: 21, gambar: 'temp_camping_site2.png', nama: 'Tenda Bivvy' },
  
  // SLEEPING BAG (5 items)
  { id: 5, gambar: 'image copy 16.png', nama: 'Sleeping Bag Dewasa' },
  { id: 6, gambar: 'Cuplikan layar 2026-12-07 012121.png', nama: 'Sleeping Bag Anak' },
  { id: 7, gambar: 'Cuplikan layar 2026-12-07 011958.png', nama: 'Sleeping Bag Winter' },
  { id: 22, gambar: 'image copy 18.png', nama: 'Sleeping Bag Mummy' },
  { id: 23, gambar: 'image copy 17.png', nama: 'Sleeping Bag Double' },
  
  // ALAT MASAK (6 items)
  { id: 8, gambar: 'image.png', nama: 'Kompor Portable' },
  { id: 9, gambar: 'image copy.png', nama: 'Set Peralatan Masak' },
  { id: 10, gambar: 'image copy 3.png', nama: 'Cooler Box 50L' },
  { id: 11, gambar: 'image copy 2.png', nama: 'Water Jug 10L' },
  { id: 24, gambar: 'Cuplikan layar 2026-12-07 012252.png', nama: 'Portable Grill BBQ' },
  { id: 25, gambar: 'Cuplikan layar 2026-12-07 012204.png', nama: 'French Press Coffee Maker' },
  
  // PENERANGAN (6 items)
  { id: 12, gambar: 'image copy 13.png', nama: 'Lampu Lentera LED' },
  { id: 13, gambar: 'image copy 12.png', nama: 'Headlamp 500 Lumens' },
  { id: 14, gambar: 'image copy 14.png', nama: 'Senter Taktis' },
  { id: 15, gambar: 'image copy 15.png', nama: 'Lampu Gantung Solar' },
  { id: 26, gambar: 'image copy 10.png', nama: 'Power Bank 20000mAh' },
  { id: 27, gambar: 'image copy 11.png', nama: 'Solar Panel Charger' },
  
  // CARRIER (6 items)
  { id: 16, gambar: 'image copy 7.png', nama: 'Carrier 60L' },
  { id: 17, gambar: 'image copy 8.png', nama: 'Daypack 30L' },
  { id: 18, gambar: 'image copy 6.png', nama: 'Tas Gunung 80L' },
  { id: 19, gambar: 'image copy 9.png', nama: 'Dry Bag Waterproof' },
  { id: 28, gambar: 'image copy 5.png', nama: 'Carrier Baby' },
  { id: 29, gambar: 'image copy 4.png', nama: 'Trolley Bag Camping' },
];

async function updateImages() {
  let connection;
  
  try {
    connection = await mysql.createConnection({
      host: process.env.DB_HOST || 'localhost',
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASSWORD || '',
      database: process.env.DB_NAME || 'camping_rental',
      port: parseInt(process.env.DB_PORT || '3306'),
    });

    console.log('✅ Connected to database');
    console.log('🔄 Updating image mappings...\n');

    for (const item of imageMapping) {
      await connection.execute(
        'UPDATE equipment SET gambar = ? WHERE id = ?',
        [item.gambar, item.id]
      );
      console.log(`✓ ID ${item.id}: ${item.nama} → ${item.gambar}`);
    }

    console.log('\n✅ All images updated successfully!');
    console.log('\n📋 Verification:');
    
    const [rows] = await connection.execute(
      'SELECT id, nama_alat, gambar, kategori_id FROM equipment ORDER BY kategori_id, id'
    );
    
    console.table(rows);

  } catch (error) {
    console.error('❌ Error:', error);
    process.exit(1);
  } finally {
    if (connection) {
      await connection.end();
      console.log('\n🔌 Database connection closed');
    }
  }
}

updateImages();
