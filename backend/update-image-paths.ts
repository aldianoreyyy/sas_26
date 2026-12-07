import pool from './src/config/database';

const imageMapping = [
  { id: 1, image: 'tenda_dome.jpg' },
  { id: 2, image: 'tenda_tunnel.jpg' },
  { id: 3, image: 'tenda_ultralight.jpg' },
  { id: 4, image: 'tenda_family.jpg' },
  { id: 5, image: 'sleeping_bag_mummy.jpg' },
  { id: 6, image: 'sleeping_bag_rectangular.jpg' },
  { id: 7, image: 'sleeping_bag_double.jpg' },
  { id: 8, image: 'kompor_gas.jpg' },
  { id: 9, image: 'cooking_set.jpg' },
  { id: 10, image: 'kompor_alcohol.jpg' },
  { id: 11, image: 'dutch_oven.jpg' },
  { id: 12, image: 'headlamp.jpg' },
  { id: 13, image: 'lantern.jpg' },
  { id: 14, image: 'senter.jpg' },
  { id: 15, image: 'string_light.jpg' },
  { id: 16, image: 'carrier_60l.jpg' },
  { id: 17, image: 'carrier_80l.jpg' },
  { id: 18, image: 'daypack.jpg' },
  { id: 19, image: 'carrier_ultralight.jpg' },
  { id: 20, image: 'tenda_hexagonal.jpg' },
  { id: 21, image: 'tenda_popup.jpg' },
  { id: 22, image: 'sleeping_bag_kids.jpg' },
  { id: 23, image: 'sleeping_bag_extreme.jpg' },
  { id: 24, image: 'grill_bbq.jpg' },
  { id: 25, image: 'french_press.jpg' },
  { id: 26, image: 'powerbank_solar.jpg' },
  { id: 27, image: 'emergency_flare.jpg' },
  { id: 28, image: 'carrier_women.jpg' },
  { id: 29, image: 'carrier_toddler.jpg' }
];

async function updateImagePaths() {
  try {
    console.log('🔄 Updating image paths to local files...\n');

    for (const item of imageMapping) {
      await pool.query(
        'UPDATE equipment SET gambar = ? WHERE id = ?',
        [item.image, item.id]
      );
      console.log(`✅ ID ${item.id}: ${item.image}`);
    }

    console.log('\n✅ All image paths updated to local files!');
    
    // Verify
    const [rows] = await pool.query('SELECT id, nama_alat, gambar FROM equipment ORDER BY id');
    
    console.log('\n📋 Updated Equipment:');
    (rows as any[]).forEach((item) => {
      console.log(`   [${item.id}] ${item.nama_alat} → ${item.gambar}`);
    });

    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error);
    process.exit(1);
  }
}

updateImagePaths();
