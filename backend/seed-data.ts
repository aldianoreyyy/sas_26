import mysql from 'mysql2/promise';
import dotenv from 'dotenv';

dotenv.config();

async function seedData() {
  console.log('🌱 Seeding sample data...\n');
  
  const connection = await mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '3306'),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'camping_rental',
  });

  try {
    // Check if categories already exist
    const [existingCategories]: any = await connection.query(
      'SELECT COUNT(*) as count FROM categories'
    );

    if (existingCategories[0].count === 0) {
      console.log('Adding categories...');
      await connection.query(`
        INSERT INTO categories (nama_kategori, deskripsi) VALUES
        ('Tenda', 'Berbagai jenis tenda untuk camping'),
        ('Sleeping Bag', 'Sleeping bag dan perlengkapan tidur'),
        ('Alat Masak', 'Kompor, peralatan masak camping'),
        ('Penerangan', 'Senter, lampu camping, headlamp'),
        ('Carrier', 'Tas carrier untuk mendaki')
      `);
      console.log('✅ Categories added\n');
    } else {
      console.log('✅ Categories already exist\n');
    }

    // Check if equipment already exist
    const [existingEquipment]: any = await connection.query(
      'SELECT COUNT(*) as count FROM equipment'
    );

    if (existingEquipment[0].count === 0) {
      console.log('Adding equipment...');
      await connection.query(`
        INSERT INTO equipment (nama_alat, deskripsi, harga_sewa, stok, gambar, kategori_id) VALUES
        ('Tenda Kapasitas 4 Orang', 'Tenda dome waterproof untuk 4 orang, mudah dipasang, dilengkapi flysheet', 75000, 10, 'https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=500', 1),
        ('Tenda Kapasitas 2 Orang', 'Tenda ultralight untuk 2 orang, cocok untuk hiking', 50000, 15, 'https://images.unsplash.com/photo-1478131143081-80f7f84ca84d?w=500', 1),
        ('Sleeping Bag -5°C', 'Sleeping bag musim dingin, tahan suhu hingga -5°C', 40000, 20, 'https://images.unsplash.com/photo-1520338258525-440807e3daf1?w=500', 2),
        ('Sleeping Bag +10°C', 'Sleeping bag musim panas, ringan dan compact', 25000, 25, 'https://images.unsplash.com/photo-1562820229-6a86ba4ede38?w=500', 2),
        ('Kompor Portable Gas', 'Kompor camping 1 tungku dengan gas canister', 30000, 15, 'https://images.unsplash.com/photo-1455619452474-d2be8b1e70cd?w=500', 3),
        ('Nesting Cook Set', 'Set peralatan masak camping 4 pcs dengan tas', 35000, 12, 'https://images.unsplash.com/photo-1584632694991-e43e78af6137?w=500', 3),
        ('Headlamp LED', 'Lampu kepala LED 300 lumens, waterproof', 20000, 30, 'https://images.unsplash.com/photo-1513506003901-1e6a229e2d15?w=500', 4),
        ('Lampu Camping LED', 'Lampu gantung camping, bisa power bank', 25000, 20, 'https://images.unsplash.com/photo-1539031332228-8c3e98e4ba1b?w=500', 4),
        ('Carrier 60L', 'Tas carrier 60 liter dengan rain cover', 50000, 10, 'https://images.unsplash.com/photo-1622260614153-03223fb72052?w=500', 5),
        ('Carrier 40L', 'Tas carrier 40 liter, cocok untuk day hiking', 35000, 15, 'https://images.unsplash.com/photo-1503596476-1c12a8ba09a9?w=500', 5)
      `);
      console.log('✅ Equipment added\n');
    } else {
      console.log('✅ Equipment already exist\n');
    }

    // Show summary
    const [categoryCount]: any = await connection.query('SELECT COUNT(*) as count FROM categories');
    const [equipmentCount]: any = await connection.query('SELECT COUNT(*) as count FROM equipment');
    const [userCount]: any = await connection.query('SELECT COUNT(*) as count FROM users');

    console.log('📊 Database Summary:');
    console.log(`   - Categories: ${categoryCount[0].count}`);
    console.log(`   - Equipment: ${equipmentCount[0].count}`);
    console.log(`   - Users: ${userCount[0].count}`);
    console.log('\n✅ Seeding completed!');

    await connection.end();

  } catch (error: any) {
    console.error('❌ Error:', error.message);
    await connection.end();
    process.exit(1);
  }
}

seedData();
