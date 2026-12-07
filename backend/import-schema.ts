import mysql from 'mysql2/promise';
import dotenv from 'dotenv';
import fs from 'fs';
import path from 'path';

dotenv.config();

async function importSchema() {
  console.log('📦 Importing database schema...\n');
  
  const dbConfig = {
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '3306'),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'camping_rental',
    multipleStatements: true, // Important for running multiple queries
  };

  try {
    // Read SQL file
    const sqlPath = path.join(__dirname, 'database_schema.sql');
    const sql = fs.readFileSync(sqlPath, 'utf-8');
    
    console.log('✅ SQL file loaded');
    
    // Connect to database
    const connection = await mysql.createConnection(dbConfig);
    console.log('✅ Connected to database');
    
    // Execute SQL
    console.log('⏳ Executing SQL statements...');
    await connection.query(sql);
    console.log('✅ Schema imported successfully!\n');
    
    // Verify tables
    const [tables]: any = await connection.query('SHOW TABLES');
    console.log(`📊 Created ${tables.length} tables:`);
    tables.forEach((table: any) => {
      console.log(`   - ${Object.values(table)[0]}`);
    });
    
    // Check users
    const [users]: any = await connection.query('SELECT id, nama, email, role FROM users');
    console.log(`\n👥 Inserted ${users.length} default users:`);
    users.forEach((user: any) => {
      console.log(`   - ${user.email} (${user.role})`);
    });
    
    await connection.end();
    console.log('\n✅ Import completed successfully!');
    
  } catch (error: any) {
    console.error('❌ Error:', error.message);
    process.exit(1);
  }
}

importSchema();
