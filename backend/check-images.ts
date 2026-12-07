import pool from './src/config/database';

async function checkImages() {
  try {
    // Count total equipment
    const [countResult] = await pool.query('SELECT COUNT(*) as total FROM equipment');
    const total = (countResult as any[])[0].total;
    
    console.log(`\n📊 Total Equipment: ${total}\n`);
    
    // Count by category
    const [categoryCount] = await pool.query(`
      SELECT c.nama_kategori, COUNT(e.id) as count
      FROM categories c
      LEFT JOIN equipment e ON c.id = e.kategori_id
      GROUP BY c.id, c.nama_kategori
      ORDER BY c.nama_kategori
    `);
    
    console.log('📦 Equipment by Category:');
    (categoryCount as any[]).forEach((cat) => {
      console.log(`   ${cat.nama_kategori}: ${cat.count} items`);
    });
    
    // Show all equipment names
    const [allEquipment] = await pool.query(`
      SELECT e.id, e.nama_alat, c.nama_kategori
      FROM equipment e
      LEFT JOIN categories c ON e.kategori_id = c.id
      ORDER BY c.nama_kategori, e.id
    `);
    
    console.log('\n📋 All Equipment:');
    (allEquipment as any[]).forEach((item) => {
      console.log(`   [${item.id}] ${item.nama_alat} (${item.nama_kategori})`);
    });
    
    process.exit(0);
  } catch (error) {
    console.error('Error:', error);
    process.exit(1);
  }
}

checkImages();
