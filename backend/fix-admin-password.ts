import mysql from 'mysql2/promise';
import bcrypt from 'bcrypt';
import dotenv from 'dotenv';

dotenv.config();

async function fixAdminPassword() {
  console.log('🔧 Fixing admin password...\n');
  
  const dbConfig = {
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '3306'),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'camping_rental',
  };

  try {
    const connection = await mysql.createConnection(dbConfig);
    console.log('✅ Connected to database');
    
    // Hash the password 'admin123'
    const plainPassword = 'admin123';
    const hashedPassword = await bcrypt.hash(plainPassword, 10);
    
    console.log('🔐 Password hashed successfully');
    console.log(`Plain: ${plainPassword}`);
    console.log(`Hashed: ${hashedPassword.substring(0, 30)}...\n`);
    
    // Update admin password
    await connection.query(
      'UPDATE users SET password = ? WHERE email = ?',
      [hashedPassword, 'admin@camp.com']
    );
    
    console.log('✅ Admin password updated');
    
    // Verify by trying to compare
    const [users]: any = await connection.query(
      'SELECT password FROM users WHERE email = ?',
      ['admin@camp.com']
    );
    
    if (users.length > 0) {
      const isValid = await bcrypt.compare(plainPassword, users[0].password);
      console.log(`\n🧪 Verification: ${isValid ? '✅ Password valid' : '❌ Password invalid'}`);
    }
    
    await connection.end();
    console.log('\n✅ Done! Admin can now login with:');
    console.log('   Email: admin@camp.com');
    console.log('   Password: admin123');
    
  } catch (error: any) {
    console.error('❌ Error:', error.message);
    process.exit(1);
  }
}

fixAdminPassword();
