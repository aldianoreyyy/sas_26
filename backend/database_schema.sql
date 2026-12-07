-- Database: camping_rental
CREATE DATABASE IF NOT EXISTS camping_rental;
USE camping_rental;

-- Table: users
CREATE TABLE IF NOT EXISTS users (
  id INT PRIMARY KEY AUTO_INCREMENT,
  nama VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  no_hp VARCHAR(20) NOT NULL,
  alamat TEXT,
  role ENUM('admin', 'customer') DEFAULT 'customer',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Table: categories
CREATE TABLE IF NOT EXISTS categories (
  id INT PRIMARY KEY AUTO_INCREMENT,
  nama_kategori VARCHAR(100) NOT NULL,
  deskripsi TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Table: equipment
CREATE TABLE IF NOT EXISTS equipment (
  id INT PRIMARY KEY AUTO_INCREMENT,
  nama_alat VARCHAR(100) NOT NULL,
  deskripsi TEXT NOT NULL,
  harga_sewa DECIMAL(10, 2) NOT NULL,
  stok INT NOT NULL DEFAULT 0,
  gambar VARCHAR(255),
  kategori_id INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (kategori_id) REFERENCES categories(id) ON DELETE SET NULL
);

-- Table: rentals
CREATE TABLE IF NOT EXISTS rentals (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  tanggal_mulai DATE NOT NULL,
  tanggal_selesai DATE NOT NULL,
  total_harga DECIMAL(10, 2) NOT NULL,
  status_pesanan ENUM('menunggu_pembayaran', 'menunggu_verifikasi', 'dikonfirmasi', 'sedang_disewa', 'menunggu_pengembalian', 'selesai', 'dibatalkan') DEFAULT 'menunggu_pembayaran',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Table: rental_details
CREATE TABLE IF NOT EXISTS rental_details (
  id INT PRIMARY KEY AUTO_INCREMENT,
  rental_id INT NOT NULL,
  equipment_id INT NOT NULL,
  jumlah INT NOT NULL,
  harga_sewa DECIMAL(10, 2) NOT NULL,
  subtotal DECIMAL(10, 2) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (rental_id) REFERENCES rentals(id) ON DELETE CASCADE,
  FOREIGN KEY (equipment_id) REFERENCES equipment(id) ON DELETE CASCADE
);

-- Table: payments
CREATE TABLE IF NOT EXISTS payments (
  id INT PRIMARY KEY AUTO_INCREMENT,
  rental_id INT NOT NULL,
  metode_pembayaran VARCHAR(50) NOT NULL,
  bukti_pembayaran VARCHAR(255),
  status_pembayaran ENUM('menunggu', 'disetujui', 'ditolak') DEFAULT 'menunggu',
  tanggal_pembayaran TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  verified_at TIMESTAMP NULL,
  verified_by INT,
  catatan TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (rental_id) REFERENCES rentals(id) ON DELETE CASCADE,
  FOREIGN KEY (verified_by) REFERENCES users(id) ON DELETE SET NULL
);

-- Table: returns
CREATE TABLE IF NOT EXISTS returns (
  id INT PRIMARY KEY AUTO_INCREMENT,
  rental_id INT NOT NULL,
  tanggal_pengembalian TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  kondisi_alat TEXT NOT NULL,
  denda DECIMAL(10, 2) DEFAULT 0,
  catatan TEXT,
  verified_by INT,
  status ENUM('menunggu_verifikasi', 'diterima', 'ditolak') DEFAULT 'menunggu_verifikasi',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (rental_id) REFERENCES rentals(id) ON DELETE CASCADE,
  FOREIGN KEY (verified_by) REFERENCES users(id) ON DELETE SET NULL
);

-- Insert default admin user (password: admin123)
INSERT INTO users (nama, email, password, no_hp, role) 
VALUES (
  'Admin',
  'admin@camp.com',
  '$2b$10$8vZ4QJ0bZxK0YVqGxJZxJ.xK8xKxKxKxKxKxKxKxKxKxKxKxKxK',
  '081234567890',
  'admin'
) ON DUPLICATE KEY UPDATE id=id;

-- Insert sample categories
INSERT INTO categories (nama_kategori, deskripsi) VALUES
('Tenda', 'Berbagai jenis tenda untuk camping'),
('Sleeping Bag', 'Sleeping bag dan perlengkapan tidur'),
('Alat Masak', 'Kompor, peralatan masak camping'),
('Penerangan', 'Senter, lampu camping, headlamp'),
('Carrier', 'Tas carrier untuk mendaki');
