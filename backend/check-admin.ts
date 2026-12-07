import mysql from 'mysql2/promise';
import bcrypt from 'bcrypt';
import dotenv from 'dotenv';

dotenv.config();

async function checkAdmin() {
  console.log('🔍 Checking admin user...\n');
  
  const dbConfig = {
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '3306'),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'camping_rental',
  };

  try {
    const connection = await mysql.createConnection(dbConfig);
    
    const [users]: any = await connection.query(
      'SELECT id, nama, email, password, role FROM users WHERE email = ?',
      ['admin@camp.com']
    );
    
    if (users.length === 0) {
      console.log('❌ Admin user not found!');
      return;
    }
    
    const admin = users[0];
    console.log('Admin user found:');
    console.log(`  ID: ${admin.id}`);
    console.log(`  Nama: ${admin.nama}`);
    console.log(`  Email: ${admin.email}`);
    console.log(`  Role: ${admin.role}`);
    console.log(`  Password hash: ${admin.password.substring(0, 30)}...\n`);
    
    // Test password comparison
    const testPassword = 'admin123';
    console.log(`Testing password: "${testPassword}"`);
    
    const isValid = await bcrypt.compare(testPassword, admin.password);
    console.log(`Result: ${isValid ? '✅ VALID' : '❌ INVALID'}\n`);
    
    if (!isValid) {
      // Try to check what's wrong
      console.log('Debugging bcrypt:');
      console.log(`  Salt rounds detected: ${admin.password.substring(4, 6)}`);
      console.log(`  Hash algorithm: ${admin.password.substring(0, 4)}`);
      
      // Generate a new hash to compare
      const newHash = await bcrypt.hash(testPassword, 10);
      console.log(`  New hash example: ${newHash.substring(0, 30)}...`);
      console.log(`  Stored hash: ${admin.password.substring(0, 30)}...`);
    }
    
    await connection.end();
    
  } catch (error: any) {
    console.error('❌ Error:', error.message);
    process.exit(1);
  }
}

checkAdmin();
