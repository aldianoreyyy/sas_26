import mysql from 'mysql2/promise';
import dotenv from 'dotenv';

dotenv.config();

async function testDatabase() {
  console.log('🔍 Testing database connection...\n');
  
  const dbConfig = {
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '3306'),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'camping_rental',
  };

  console.log('Configuration:');
  console.log(`- Host: ${dbConfig.host}`);
  console.log(`- Port: ${dbConfig.port}`);
  console.log(`- User: ${dbConfig.user}`);
  console.log(`- Password: ${dbConfig.password ? '***' + dbConfig.password.slice(-2) : '(empty)'}`);
  console.log(`- Database: ${dbConfig.database}\n`);

  try {
    // Test connection without database first
    console.log('Step 1: Testing MySQL server connection...');
    const tempConnection = await mysql.createConnection({
      host: dbConfig.host,
      port: dbConfig.port,
      user: dbConfig.user,
      password: dbConfig.password,
    });
    console.log('✅ MySQL server connected\n');

    // Check if database exists
    console.log('Step 2: Checking if database exists...');
    const [databases]: any = await tempConnection.query(
      `SHOW DATABASES LIKE '${dbConfig.database}'`
    );
    
    if (databases.length === 0) {
      console.log(`⚠️  Database '${dbConfig.database}' not found`);
      console.log('Creating database...');
      await tempConnection.query(`CREATE DATABASE ${dbConfig.database}`);
      console.log('✅ Database created\n');
    } else {
      console.log(`✅ Database '${dbConfig.database}' exists\n`);
    }
    
    await tempConnection.end();

    // Connect to specific database
    console.log('Step 3: Connecting to database...');
    const connection = await mysql.createConnection(dbConfig);
    console.log('✅ Connected to database\n');

    // Check tables
    console.log('Step 4: Checking tables...');
    const [tables]: any = await connection.query('SHOW TABLES');
    
    if (tables.length === 0) {
      console.log('⚠️  No tables found. You need to run database_schema.sql\n');
      console.log('Run this command in MySQL Workbench or terminal:');
      console.log(`mysql -u ${dbConfig.user} -p < database_schema.sql\n`);
    } else {
      console.log(`✅ Found ${tables.length} tables:`);
      tables.forEach((table: any) => {
        console.log(`   - ${Object.values(table)[0]}`);
      });
      console.log('');
    }

    // Check users table
    console.log('Step 5: Checking users table...');
    try {
      const [users]: any = await connection.query('SELECT id, nama, email, role FROM users');
      console.log(`✅ Users table exists with ${users.length} users`);
      if (users.length > 0) {
        console.log('Existing users:');
        users.forEach((user: any) => {
          console.log(`   - ${user.email} (${user.role})`);
        });
      }
    } catch (error: any) {
      console.log('❌ Users table not found or error:', error.message);
    }

    await connection.end();
    console.log('\n✅ All tests completed successfully!');
    
  } catch (error: any) {
    console.error('\n❌ Error:', error.message);
    
    if (error.code === 'ECONNREFUSED') {
      console.log('\n💡 Solution: MySQL server is not running. Start it with:');
      console.log('   - Windows: Start MySQL service from Services or XAMPP');
      console.log('   - Or check if MySQL is installed');
    } else if (error.code === 'ER_ACCESS_DENIED_ERROR') {
      console.log('\n💡 Solution: Wrong username or password.');
      console.log('   Update DB_PASSWORD in .env file with your MySQL root password');
    }
    
    process.exit(1);
  }
}

testDatabase();
