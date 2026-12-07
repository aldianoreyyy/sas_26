import pool from './src/config/database';

const imageReplacements = [
  // ID 6 - Sleeping Bag Rectangular
  {
    id: 6,
    newUrl: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800'
  },
  // ID 7 - Sleeping Bag Double
  {
    id: 7,
    newUrl: 'https://images.unsplash.com/photo-1540979388789-6cee28a1cdc9?w=800'
  },
  // ID 10 - Kompor Alcohol Burner
  {
    id: 10,
    newUrl: 'https://images.unsplash.com/photo-1455849318743-b2233052fcff?w=800'
  },
  // ID 19 - Carrier Ultralight 45L
  {
    id: 19,
    newUrl: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800'
  }
];

async function fixBrokenImages() {
  try {
    console.log('🔧 Fixing broken image URLs...\n');

    for (const replacement of imageReplacements) {
      await pool.query(
        'UPDATE equipment SET gambar = ? WHERE id = ?',
        [replacement.newUrl, replacement.id]
      );
      console.log(`✅ Updated ID ${replacement.id}`);
    }

    console.log(`\n✅ Fixed ${imageReplacements.length} broken images!`);
    
    // Verify
    const [rows] = await pool.query(
      'SELECT id, nama_alat, gambar FROM equipment WHERE id IN (6,7,10,19)'
    );
    
    console.log('\n📸 Updated URLs:');
    (rows as any[]).forEach((item) => {
      console.log(`   [${item.id}] ${item.nama_alat}`);
      console.log(`       ${item.gambar}`);
    });

    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error);
    process.exit(1);
  }
}

fixBrokenImages();
