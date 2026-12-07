# TAHAP 2: Testing Login & Register

## File yang Telah Dibuat

### ✅ Widgets (2 files)
1. `lib/widgets/custom_textfield.dart` - Custom text input field
2. `lib/widgets/custom_button.dart` - Custom button dengan loading state

### ✅ Screens (4 files)
1. `lib/screens/splash_screen.dart` - Updated dengan auto navigation
2. `lib/screens/auth/login_screen.dart` - Halaman login
3. `lib/screens/auth/register_screen.dart` - Halaman register
4. `lib/screens/customer/home_screen.dart` - Temporary home customer
5. `lib/screens/admin/dashboard_screen.dart` - Temporary dashboard admin

## Cara Testing

### 1. Jalankan Backend (Terminal 1)
```bash
cd backend
npm run dev
```

Server akan berjalan di `http://localhost:3000`

### 2. Jalankan Flutter di Chrome (Terminal 2)
```bash
flutter run -d chrome
```

### 3. Jalankan Flutter di Android Emulator (Alternative)
```bash
# Buka Android Emulator di Android Studio terlebih dahulu
flutter run
```

## Skenario Testing

### A. Test Splash Screen
1. Aplikasi dibuka
2. Tampil splash screen 3 detik
3. Otomatis pindah ke login (jika belum login)
4. ✅ Cek: Logo, nama app, loading indicator

### B. Test Register
1. Di login screen, klik "Daftar Sekarang"
2. Isi form:
   - Nama: John Doe
   - Email: john@example.com
   - No HP: 081234567890
   - Alamat: Jl. Camping No. 123 (optional)
   - Password: 123456
   - Konfirmasi Password: 123456
3. Klik "Daftar"
4. ✅ Cek: Success message & kembali ke login

### C. Test Login Customer
1. Di login screen, isi:
   - Email: john@example.com
   - Password: 123456
2. Klik "Masuk"
3. ✅ Cek: 
   - Success message
   - Pindah ke home customer
   - Tampil nama user

### D. Test Login Admin (Jika ada admin di database)
1. Di login screen, isi:
   - Email: admin@camprent.com
   - Password: admin123
2. Klik "Masuk"
3. ✅ Cek:
   - Pindah ke dashboard admin
   - Tampil role admin

### E. Test Logout
1. Di home/dashboard, klik icon logout (kanan atas)
2. Konfirmasi logout
3. ✅ Cek: Kembali ke login screen

### F. Test Validasi Form
1. **Login - Email kosong**
   - Email: (kosong)
   - Password: 123456
   - ✅ Error: "Email tidak boleh kosong"

2. **Login - Password kosong**
   - Email: test@test.com
   - Password: (kosong)
   - ✅ Error: "Password tidak boleh kosong"

3. **Register - Password tidak sama**
   - Password: 123456
   - Konfirmasi: 654321
   - ✅ Error: "Password tidak sama"

### G. Test Auto Navigation (Setelah Login)
1. Login sebagai customer
2. Close app
3. Buka app lagi
4. ✅ Cek: Langsung masuk ke home customer (tidak ke login)

## API Endpoints yang Digunakan

1. **POST /api/auth/register**
   - Body: { nama, email, password, no_hp, alamat }
   - Response: { success, message, data }

2. **POST /api/auth/login**
   - Body: { email, password }
   - Response: { success, message, data: { token, user } }

3. **GET /api/auth/me**
   - Header: Authorization Bearer token
   - Response: { success, data: user }

## Error yang Mungkin Terjadi

### 1. "Tidak ada koneksi internet"
**Solusi:**
- Pastikan backend berjalan di `http://localhost:3000`
- Test backend: `curl http://localhost:3000`
- Cek Base URL di `lib/config/api_config.dart`

### 2. "CORS Error" (di Chrome)
**Solusi:**
- Tambahkan CORS di backend (sudah ditambahkan di `backend/src/app.ts`)
- Restart backend

### 3. Android Emulator tidak bisa connect
**Solusi:**
- Gunakan IP `10.0.2.2` bukan `localhost`
- Atau gunakan IP komputer: `ipconfig` (Windows) / `ifconfig` (Mac/Linux)
- Update `lib/config/api_config.dart`

### 4. "Email sudah terdaftar"
**Solusi:**
- Gunakan email berbeda
- Atau hapus user dari database MySQL

## Fitur yang Sudah Berfungsi

✅ Splash screen dengan auto navigation  
✅ Login dengan validasi  
✅ Register dengan validasi  
✅ Simpan token JWT  
✅ Simpan user data  
✅ Role-based navigation (customer/admin)  
✅ Logout dengan konfirmasi  
✅ Show/hide password  
✅ Loading indicator  
✅ Error handling  
✅ Success/error messages  

## Screenshots Checklist

- [ ] Splash Screen
- [ ] Login Screen
- [ ] Register Screen  
- [ ] Login - Email error
- [ ] Login - Password error
- [ ] Register - Password tidak sama
- [ ] Customer Home
- [ ] Admin Dashboard
- [ ] Logout confirmation

## Next Steps

Setelah Tahap 2 berhasil, lanjut ke:
- **Tahap 3:** Home & Katalog Customer
  - Banner camping
  - Search bar
  - Kategori
  - Daftar alat
  - Bottom navigation

## Notes

- Backend WAJIB running sebelum test Flutter
- Token disimpan di SharedPreferences
- User data disimpan di SharedPreferences
- Auto login jika token masih valid
- Role ditentukan dari backend, bukan input user
