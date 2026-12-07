# Backend - Sistem Penyewaan Alat Camping

Backend REST API menggunakan Node.js, Express.js, TypeScript, dan MySQL.

## 🚀 Setup

### 1. Install Dependencies
```bash
cd backend
npm install
```

### 2. Setup Database MySQL

**Buat database:**
```bash
mysql -u root -p
```

**Import schema:**
```sql
source database_schema.sql
```

Atau copy-paste isi file `database_schema.sql` ke MySQL Workbench/phpMyAdmin.

### 3. Konfigurasi .env

Edit file `.env` sesuaikan dengan database Anda:
```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=camping_rental
```

### 4. Jalankan Server
```bash
npm run dev
```

Server akan berjalan di `http://localhost:3000`

## 📡 API Endpoints

### Authentication

#### Register
```http
POST /api/auth/register
Content-Type: application/json

{
  "nama": "John Doe",
  "email": "john@example.com",
  "password": "123456",
  "no_hp": "081234567890",
  "alamat": "Jl. Camping No. 123"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Registrasi berhasil",
  "data": {
    "message": "Silakan login dengan akun Anda"
  }
}
```

#### Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "john@example.com",
  "password": "123456"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Login berhasil",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 1,
      "nama": "John Doe",
      "email": "john@example.com",
      "role": "customer"
    }
  }
}
```

#### Get Current User
```http
GET /api/auth/me
Authorization: Bearer {token}
```

**Response:**
```json
{
  "success": true,
  "message": "Data user berhasil diambil",
  "data": {
    "id": 1,
    "nama": "John Doe",
    "email": "john@example.com",
    "role": "customer"
  }
}
```

## 🧪 Testing dengan Postman/Thunder Client

### 1. Register User Baru
- Method: POST
- URL: `http://localhost:3000/api/auth/register`
- Body (JSON):
```json
{
  "nama": "Test User",
  "email": "test@test.com",
  "password": "123456",
  "no_hp": "081234567890"
}
```

### 2. Login
- Method: POST
- URL: `http://localhost:3000/api/auth/login`
- Body (JSON):
```json
{
  "email": "test@test.com",
  "password": "123456"
}
```

Copy `token` dari response!

### 3. Get Current User
- Method: GET
- URL: `http://localhost:3000/api/auth/me`
- Headers:
  - `Authorization`: `Bearer {paste_token_here}`

## 📁 Struktur File

```
backend/
├── src/
│   ├── config/
│   │   └── database.ts          # Database connection
│   ├── controllers/
│   │   └── authController.ts    # Auth logic
│   ├── middleware/
│   │   └── authMiddleware.ts    # JWT & Role middleware
│   ├── routes/
│   │   └── authRoutes.ts        # Auth endpoints
│   ├── schemas/
│   │   └── authSchemas.ts       # Zod validation
│   ├── types/
│   │   └── index.ts             # TypeScript types
│   ├── utils/
│   │   └── responseHandler.ts   # Response helpers
│   └── app.ts                   # Main app
├── .env                         # Environment variables
├── database_schema.sql          # SQL schema
├── package.json
├── tsconfig.json
└── README.md
```

## ✅ Fitur yang Sudah Dibuat

- ✅ Database connection dengan MySQL
- ✅ Register user (auto role customer)
- ✅ Login dengan JWT
- ✅ Password hashing dengan bcrypt
- ✅ Middleware authentication
- ✅ Middleware authorization (role-based)
- ✅ Input validation dengan Zod
- ✅ Error handling
- ✅ Response handler konsisten

## 🔐 Default Admin Account

```
Email: admin@camp.com
Password: admin123
Role: admin
```

## 🐛 Troubleshooting

### Database Connection Error
1. Pastikan MySQL running
2. Cek kredensial di `.env`
3. Pastikan database sudah dibuat

### JWT Error
1. Pastikan `JWT_SECRET` ada di `.env`
2. Token harus dikirim dengan format: `Bearer {token}`

## 📝 Next Steps

Tahap selanjutnya akan membuat:
- CRUD Equipment (Alat Camping)
- CRUD Categories
- Rental Management
- Payment Management
- Return Management
