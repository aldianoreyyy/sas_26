import express, { Application, Request, Response } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import path from 'path';
import { testConnection } from './config/database';
import { getKatalog } from './controllers/equipmentController';
import authRoutes from './routes/authRoutes';
import equipmentRoutes from './routes/equipmentRoutes';
import categoryRoutes from './routes/categoryRoutes';
import rentalRoutes from './routes/rentalRoutes';
import paymentRoutes from './routes/paymentRoutes';
import adminUserRoutes from './routes/adminUserRoutes';
import returnRoutes from './routes/returnRoutes';

dotenv.config();

const app: Application = express();
const portSetting = process.env.PORT?.trim() || '3000';
const PORT = Number(portSetting);
if (!Number.isInteger(PORT) || PORT < 1 || PORT > 65535) {
  throw new Error(
    `PORT must be an integer between 1 and 65535; received "${portSetting}"`
  );
}

// Middleware
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  credentials: true
}));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Serve static images from assets folder
app.use('/api/image', express.static('assets/images/equipment', {
  maxAge: '1d',
  setHeaders: (res) => {
    res.set('Cache-Control', 'public, max-age=86400');
  }
}));
app.use(
  '/uploads/equipment',
  express.static(path.join(__dirname, '../uploads/equipment'))
);

// Serve preview images
app.use('/api/preview', express.static('assets/images/preview', {
  maxAge: '1h'
}));

// Serve test HTML
app.get('/test-images', (req: Request, res: Response) => {
  res.sendFile(path.join(__dirname, '../test-images.html'));
});

// Serve image mapper
app.get('/image-mapper', (req: Request, res: Response) => {
  res.sendFile(path.join(__dirname, '../image-mapper.html'));
});

// Serve ALL images mapper
app.get('/all-images-mapper', (req: Request, res: Response) => {
  res.sendFile(path.join(__dirname, '../all-images-mapper.html'));
});

// Image proxy endpoint to handle CORS
app.get('/api/image-proxy', async (req: Request, res: Response) => {
  try {
    const imageUrl = req.query.url as string;
    if (!imageUrl) {
      return res.status(400).json({ error: 'URL parameter required' });
    }

    const response = await fetch(imageUrl);
    if (!response.ok) {
      return res.status(response.status).json({ error: 'Failed to fetch image' });
    }
    const buffer = Buffer.from(await response.arrayBuffer());
    
    res.set('Content-Type', response.headers.get('content-type') || 'image/jpeg');
    res.set('Cache-Control', 'public, max-age=86400');
    res.send(buffer);
  } catch (error) {
    console.error('Image proxy error:', error);
    res.status(500).json({ error: 'Failed to fetch image' });
  }
});

// Health check
app.get('/', (req: Request, res: Response) => {
  res.json({
    success: true,
    message: 'Camping Rental API is running',
    version: '1.0.0',
  });
});

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/equipment', equipmentRoutes);
app.use('/api/categories', categoryRoutes);
app.use('/api/rentals', rentalRoutes);
app.use('/api/payments', paymentRoutes);
app.use('/api/users', adminUserRoutes);
app.use('/api/returns', returnRoutes);
app.get('/api/katalog', getKatalog);
// 404 Handler
app.use((req: Request, res: Response) => {
  res.status(404).json({
    success: false,
    message: 'Endpoint tidak ditemukan',
    errors: null,
  });
});

// Error Handler
app.use((err: any, req: Request, res: Response, next: any) => {
  console.error('Error:', err);
  
  res.status(err.status || 500).json({
    success: false,
    message: err.message || 'Terjadi kesalahan server',
    errors: err.errors || null,
  });
});

// Start server
const startServer = async () => {
  // Test database connection (tidak wajib berhasil)
  try {
    await testConnection();
  } catch (error) {
    console.log('⚠️  Database belum ready, tapi server tetap jalan');
  }
  
  app.listen(PORT, () => {
    console.log(`🚀 Server berjalan di http://localhost:${PORT}`);
    console.log(`🌐 API tersedia di http://localhost:${PORT}/api`);
    console.log(`📝 Environment: ${process.env.NODE_ENV || 'development'}`);
    console.log(`\n💡 Jika mau test API, pastikan MySQL sudah running!`);
  });
};

startServer();

export default app;
