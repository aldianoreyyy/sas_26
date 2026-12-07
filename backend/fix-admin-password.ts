import mysql, { Connection } from 'mysql2/promise';
import bcrypt from 'bcrypt';
import dotenv from 'dotenv';
import { RowDataPacket } from 'mysql2';

dotenv.config();

async function ensureAdminAccount() {
  const dbConfig = {
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '3306'),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'camping_rental',
  };

  let connection: Connection | undefined;
  try {
    connection = await mysql.createConnection(dbConfig);
    const plainPassword = 'admin123';
    const hashedPassword = await bcrypt.hash(plainPassword, 10);

    await connection.query(
      `INSERT INTO users (nama, email, password, role)
       VALUES (?, ?, ?, 'admin')
       ON DUPLICATE KEY UPDATE password = ?, role = 'admin'`,
      ['Admin', 'admin@camp.com', hashedPassword, hashedPassword]
    );

    const [users] = await connection.query<RowDataPacket[]>(
      'SELECT password, role FROM users WHERE email = ?',
      ['admin@camp.com']
    );

    if (
      users.length === 0 ||
      users[0].role !== 'admin' ||
      !(await bcrypt.compare(plainPassword, users[0].password))
    ) {
      throw new Error('Admin account verification failed');
    }

    console.log('Admin account is ready:');
    console.log('   Email: admin@camp.com');
    console.log('   Password: admin123');
  } catch (error: any) {
    console.error('Failed to prepare admin account:', error);
    process.exitCode = 1;
  } finally {
    if (connection) {
      await connection.end();
    }
  }
}

ensureAdminAccount();
