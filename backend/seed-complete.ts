import pool from './src/config/database';

const additionalEquipment = [
  // Tenda (ID kategori: 1) - add 2 more
  {
    nama_alat: 'Tenda Hexagonal 3 Orang',
    deskripsi: 'Tenda hexagonal unik dengan desain modern, ventilasi maksimal untuk 3 orang',
    harga_sewa: 85000,
    stok: 5,
    gambar: 'https://images.unsplash.com/photo-1445308394109-4ec2920981b1?w=800',
    kategori_id: 1
  },
  {
    nama_alat: 'Tenda Pop-up 2 Orang',
    deskripsi: 'Tenda instant pop-up, setup 10 detik, perfect untuk festival camping',
    harga_sewa: 60000,
    stok: 7,
    gambar: 'https://images.unsplash.com/photo-1504851149312-7a075b496cc7?w=800',
    kategori_id: 1
  },

  // Sleeping Bag (ID kategori: 2) - add 2 more
  {
    nama_alat: 'Sleeping Bag Kids Karakter',
    deskripsi: 'Sleeping bag khusus anak-anak dengan karakter lucu, hangat dan nyaman',
    harga_sewa: 25000,
    stok: 8,
    gambar: 'https://images.unsplash.com/photo-1562184552-6a87c0b4e97d?w=800',
    kategori_id: 2
  },
  {
    nama_alat: 'Sleeping Bag Extreme -15°C',
    deskripsi: 'Sleeping bag untuk gunung tinggi, tahan suhu ekstrim hingga -15°C',
    harga_sewa: 60000,
    stok: 4,
    gambar: 'https://images.unsplash.com/photo-1517760444937-f6397edcbbcd?w=800',
    kategori_id: 2
  },

  // Alat Masak (ID kategori: 3) - add 2 more
  {
    nama_alat: 'Portable Grill BBQ',
    deskripsi: 'Grill BBQ portable lipat, stainless steel untuk masak sate & BBQ',
    harga_sewa: 45000,
    stok: 6,
    gambar: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800',
    kategori_id: 3
  },
  {
    nama_alat: 'French Press Coffee Maker',
    deskripsi: 'French press outdoor untuk kopi premium saat camping, kapasitas 1L',
    harga_sewa: 20000,
    stok: 10,
    gambar: 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=800',
    kategori_id: 3
  },

  // Penerangan (ID kategori: 4) - add 2 more
  {
    nama_alat: 'Power Bank Solar Charger',
    deskripsi: 'Power bank 20000mAh dengan solar panel, charge gadget di alam',
    harga_sewa: 35000,
    stok: 8,
    gambar: 'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=800',
    kategori_id: 4
  },
  {
    nama_alat: 'Emergency Flare LED',
    deskripsi: 'Emergency light flare LED untuk signal darurat, tahan air',
    harga_sewa: 15000,
    stok: 12,
    gambar: 'https://images.unsplash.com/photo-1513506003901-1e6a229e2d15?w=800',
    kategori_id: 4
  },

  // Carrier (ID kategori: 5) - add 2 more
  {
    nama_alat: 'Carrier Women 55L',
    deskripsi: 'Carrier khusus wanita dengan fit ergonomis, 55L capacity',
    harga_sewa: 55000,
    stok: 6,
    gambar: 'https://images.unsplash.com/photo-1622260614153-03223fb72052?w=800',
    kategori_id: 5
  },
  {
    nama_alat: 'Carrier Toddler 35L + Child Seat',
    deskripsi: 'Carrier dengan dudukan anak balita, hiking bersama keluarga',
    harga_sewa: 75000,
    stok: 3,
    gambar: 'https://images.unsplash.com/photo-1473163928189-364b2c4e1135?w=800',
    kategori_id: 5
  }
];

async function seedComplete() {
  try {
    console.log('🌱 Starting complete seed...\n');

    // Check current count
    const [countResult] = await pool.query('SELECT COUNT(*) as total FROM equipment');
    const currentTotal = (countResult as any[])[0].total;
    console.log(`📊 Current equipment count: ${currentTotal}`);

    // Insert additional equipment
    for (const item of additionalEquipment) {
      await pool.query(
        `INSERT INTO equipment (nama_alat, deskripsi, harga_sewa, stok, gambar, kategori_id)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [item.nama_alat, item.deskripsi, item.harga_sewa, item.stok, item.gambar, item.kategori_id]
      );
      console.log(`   ✅ ${item.nama_alat}`);
    }

    // Check new count
    const [newCountResult] = await pool.query('SELECT COUNT(*) as total FROM equipment');
    const newTotal = (newCountResult as any[])[0].total;
    
    console.log(`\n📊 New equipment count: ${newTotal}`);
    console.log(`➕ Added: ${newTotal - currentTotal} items`);

    // Show count by category
    const [categoryCount] = await pool.query(`
      SELECT c.nama_kategori, COUNT(e.id) as count
      FROM categories c
      LEFT JOIN equipment e ON c.id = e.kategori_id
      GROUP BY c.id, c.nama_kategori
      ORDER BY c.nama_kategori
    `);
    
    console.log('\n📦 Equipment by Category:');
    (categoryCount as any[]).forEach((cat) => {
      console.log(`   ${cat.nama_kategori}: ${cat.count} items`);
    });

    console.log('\n✅ Seed completed successfully!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error);
    process.exit(1);
  }
}

seedComplete();
