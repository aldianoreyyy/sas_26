import mysql from 'mysql2/promise';
import dotenv from 'dotenv';

dotenv.config();

const sslCa = process.env.DB_SSL_CA?.replace(/\\n/g, '\n').trim();

// Database configuration
const dbConfig = {
  host: process.env.DB_HOST || 'localhost',
  port: parseInt(process.env.DB_PORT || '3306'),
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'camping_rental',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  ...(sslCa
    ? {
        ssl: {
          ca: sslCa,
          rejectUnauthorized: true,
        },
      }
    : {}),
};

// Create connection pool
const pool = mysql.createPool(dbConfig);

// Test connection
export const testConnection = async () => {
  try {
    const connection = await pool.getConnection();
    console.log('✅ Database connected successfully');
    connection.release();
    return true;
  } catch (error) {
    console.error('❌ Database connection failed:', error);
    return false;
  }
};

export default pool;
