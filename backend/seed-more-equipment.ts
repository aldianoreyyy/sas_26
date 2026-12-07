import pool from './src/config/database';

async function seedMoreEquipment() {
  try {
    console.log('🌱 Seeding more equipment data...');

    const equipmentData = [
      // Tenda (kategori_id: 1)
      {
        nama_alat: 'Tenda Dome 2 Orang Consina',
        deskripsi: 'Tenda dome waterproof untuk 2 orang, mudah dipasang, cocok untuk camping pemula',
        harga_sewa: 50000,
        stok: 8,
        gambar: 'https://images.unsplash.com/photo-1478131143081-80f7f84ca84d?w=800',
        kategori_id: 1
      },
      {
        nama_alat: 'Tenda Tunnel 4 Orang',
        deskripsi: 'Tenda tunnel spacious untuk 4 orang, ada vestibule untuk penyimpanan',
        harga_sewa: 100000,
        stok: 4,
        gambar: 'https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800',
        kategori_id: 1
      },
      {
        nama_alat: 'Tenda Ultralight 1 Orang',
        deskripsi: 'Tenda ultralight hanya 1.2kg, perfect untuk solo hiking',
        harga_sewa: 75000,
        stok: 6,
        gambar: 'https://images.unsplash.com/photo-1537565732439-3e0b2d80afb0?w=800',
        kategori_id: 1
      },
      {
        nama_alat: 'Tenda Family 6 Orang',
        deskripsi: 'Tenda besar untuk keluarga 6 orang, ada ruang tengah untuk berkumpul',
        harga_sewa: 150000,
        stok: 2,
        gambar: 'https://images.unsplash.com/photo-1476041800959-2f6bb412c8ce?w=800',
        kategori_id: 1
      },
      
      // Sleeping Bag (kategori_id: 2)
      {
        nama_alat: 'Sleeping Bag Mummy -5°C',
        deskripsi: 'Sleeping bag tipe mummy untuk suhu dingin hingga -5°C',
        harga_sewa: 40000,
        stok: 10,
        gambar: 'https://images.unsplash.com/photo-1543573986-e49e2c68f7d0?w=800',
        kategori_id: 2
      },
      {
        nama_alat: 'Sleeping Bag Rectangular',
        deskripsi: 'Sleeping bag rectangular bisa dibuka jadi selimut, comfort temperature 10°C',
        harga_sewa: 30000,
        stok: 12,
        gambar: 'https://images.unsplash.com/photo-1562519819-016d9e3cr2?w=800',
        kategori_id: 2
      },
      {
        nama_alat: 'Sleeping Bag Double',
        deskripsi: 'Sleeping bag untuk 2 orang, bisa di-zip jadi satu',
        harga_sewa: 60000,
        stok: 5,
        gambar: 'https://images.unsplash.com/photo-1584132915807-212db5a96c7d?w=800',
        kategori_id: 2
      },
      
      // Alat Masak (kategori_id: 3)
      {
        nama_alat: 'Kompor Gas Portable',
        deskripsi: 'Kompor gas portable dengan sistem windproof, efisien bahan bakar',
        harga_sewa: 25000,
        stok: 15,
        gambar: 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800',
        kategori_id: 3
      },
      {
        nama_alat: 'Cooking Set 4 Orang',
        deskripsi: 'Set lengkap: panci, wajan, piring, sendok, garpu untuk 4 orang',
        harga_sewa: 35000,
        stok: 8,
        gambar: 'https://images.unsplash.com/photo-1584990347498-3a67c0c4a159?w=800',
        kategori_id: 3
      },
      {
        nama_alat: 'Kompor Alcohol Burner',
        deskripsi: 'Kompor alcohol ultralight untuk solo camping, hanya 50 gram',
        harga_sewa: 15000,
        stok: 10,
        gambar: 'https://images.unsplash.com/photo-1565024103301-de2fc5f8bbf7?w=800',
        kategori_id: 3
      },
      {
        nama_alat: 'Dutch Oven Cast Iron',
        deskripsi: 'Dutch oven besi cor untuk memasak di atas api unggun',
        harga_sewa: 45000,
        stok: 4,
        gambar: 'https://images.unsplash.com/photo-1556911220-bff31c812dba?w=800',
        kategori_id: 3
      },
      
      // Penerangan (kategori_id: 4)
      {
        nama_alat: 'Headlamp LED Rechargeable',
        deskripsi: 'Headlamp LED 500 lumens, bisa di-charge via USB, waterproof IPX6',
        harga_sewa: 20000,
        stok: 20,
        gambar: 'https://images.unsplash.com/photo-1517594422361-5eeb8ae275a9?w=800',
        kategori_id: 4
      },
      {
        nama_alat: 'Lantern LED Camping',
        deskripsi: 'Lantern LED dengan 3 mode cahaya, bisa gantung atau standing',
        harga_sewa: 25000,
        stok: 15,
        gambar: 'https://images.unsplash.com/photo-1556911220-bff31c812dba?w=800',
        kategori_id: 4
      },
      {
        nama_alat: 'Senter Tactical LED',
        deskripsi: 'Senter tactical 1000 lumens dengan zoom focus dan strobe mode',
        harga_sewa: 30000,
        stok: 10,
        gambar: 'https://images.unsplash.com/photo-1513002749550-c59d786b8e6c?w=800',
        kategori_id: 4
      },
      {
        nama_alat: 'String Light Solar',
        deskripsi: 'Lampu string solar untuk dekorasi tenda, 10 meter, waterproof',
        harga_sewa: 15000,
        stok: 8,
        gambar: 'https://images.unsplash.com/photo-1512389098783-66b81f86e199?w=800',
        kategori_id: 4
      },
      
      // Carrier (kategori_id: 5)
      {
        nama_alat: 'Carrier 60L Deuter',
        deskripsi: 'Carrier 60L dengan sistem ventilasi punggung, rain cover included',
        harga_sewa: 60000,
        stok: 10,
        gambar: 'https://images.unsplash.com/photo-1529154691937-bc804168faac?w=800',
        kategori_id: 5
      },
      {
        nama_alat: 'Carrier 80L Expedition',
        deskripsi: 'Carrier besar 80L untuk expedisi panjang, banyak kantong',
        harga_sewa: 80000,
        stok: 6,
        gambar: 'https://images.unsplash.com/photo-1517849845537-4d257902454a?w=800',
        kategori_id: 5
      },
      {
        nama_alat: 'Daypack 25L',
        deskripsi: 'Daypack 25L untuk hiking sehari, hydration compatible',
        harga_sewa: 25000,
        stok: 15,
        gambar: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800',
        kategori_id: 5
      },
      {
        nama_alat: 'Carrier Ultralight 45L',
        deskripsi: 'Carrier ultralight 45L hanya 850 gram, untuk fast packing',
        harga_sewa: 50000,
        stok: 8,
        gambar: 'https://images.unsplash.com/photo-1565024103301-de2fc5f8bbf7?w=800',
        kategori_id: 5
      },
    ];

    for (const equipment of equipmentData) {
      await pool.query(
        `INSERT INTO equipment (nama_alat, deskripsi, harga_sewa, stok, gambar, kategori_id)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [
          equipment.nama_alat,
          equipment.deskripsi,
          equipment.harga_sewa,
          equipment.stok,
          equipment.gambar,
          equipment.kategori_id,
        ]
      );
    }

    console.log(`✅ Successfully seeded ${equipmentData.length} equipment items!`);
    console.log('📊 Total equipment in database:');
    
    const [result] = await pool.query('SELECT COUNT(*) as total FROM equipment');
    console.log(`   Total: ${(result as any)[0].total} items`);
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Error seeding data:', error);
    process.exit(1);
  }
}

seedMoreEquipment();
