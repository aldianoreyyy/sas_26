# CAMPRENT - Sistem Penyewaan Alat Camping (Flutter)

Aplikasi mobile untuk sistem penyewaan perlengkapan camping dengan Flutter dan Dart.

## Teknologi

- **Flutter** - Framework mobile
- **Dart** - Programming language
- **HTTP** - REST API client
- **SharedPreferences** - Local storage
- **Google Fonts** - Typography (Poppins)
- **Image Picker** - Upload gambar
- **Intl** - Date & time formatting

## Desain

### Warna
- **Primary Color**: #1B4332 (Hijau tua)
- **Secondary Color**: #40916C (Hijau)
- **Background**: #F8F6EF (Krem)
- **Card**: White
- **Text**: Black & Grey

### Font
- **Poppins** (via Google Fonts)

## Struktur Folder

```
lib/
├── main.dart                 # Entry point aplikasi
├── config/
│   └── api_config.dart      # Konfigurasi API
├── models/
│   ├── user_model.dart      # Model User
│   ├── equipment_model.dart # Model Equipment
│   ├── category_model.dart  # Model Category
│   ├── rental_model.dart    # Model Rental & RentalDetail
│   └── payment_model.dart   # Model Payment
├── services/
│   ├── api_service.dart     # Base API service
│   └── auth_service.dart    # Authentication service
├── screens/
│   ├── splash_screen.dart   # Splash screen
│   ├── auth/                # Halaman authentication
│   ├── customer/            # Halaman customer
│   └── admin/               # Halaman admin
├── widgets/                 # Reusable widgets
└── utils/
    └── app_theme.dart       # Theme & styling
```

## Instalasi

1. **Pastikan Flutter sudah terinstall:**
   ```bash
   flutter --version
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi:**
   ```bash
   # Android
   flutter run

   # iOS (hanya di macOS)
   flutter run -d ios

   # Chrome (untuk testing)
   flutter run -d chrome
   ```

## Konfigurasi API

Edit file `lib/config/api_config.dart` untuk mengubah Base URL:

```dart
// Untuk Android Emulator
static const String baseUrl = 'http://10.0.2.2:3000/api';

// Untuk Physical Device (ganti dengan IP komputer Anda)
static const String baseUrl = 'http://192.168.1.100:3000/api';

// Untuk iOS Simulator
static const String baseUrl = 'http://localhost:3000/api';
```

### Cara Mendapatkan IP Address:

**Windows:**
```bash
ipconfig
# Lihat IPv4 Address di bagian WiFi/Ethernet
```

**macOS/Linux:**
```bash
ifconfig
# Lihat inet address
```

## Testing Aplikasi

### Testing di Android Emulator

1. Buka Android Studio
2. Launch Android Emulator
3. Jalankan: `flutter run`

### Testing di Physical Device

1. Enable USB Debugging di Android/iOS
2. Hubungkan device ke komputer
3. Update Base URL dengan IP komputer
4. Jalankan: `flutter run`

### Testing di Chrome (Web)

```bash
flutter run -d chrome
```

> **Note:** Untuk testing API, pastikan backend sudah berjalan di `http://localhost:3000`

## Fitur Aplikasi

### Customer
- [x] Splash Screen
- [ ] Login & Register
- [ ] Home Page
- [ ] Katalog Alat
- [ ] Detail Alat
- [ ] Form Penyewaan
- [ ] Checkout
- [ ] Pembayaran & Upload Bukti
- [ ] Daftar Pesanan
- [ ] Riwayat
- [ ] Profil

### Admin
- [ ] Dashboard Admin
- [ ] Kelola Alat Camping (CRUD)
- [ ] Kelola Kategori (CRUD)
- [ ] Kelola Pesanan
- [ ] Verifikasi Pembayaran
- [ ] Pengembalian Alat
- [ ] Profil Admin

## Tahap Pengembangan

- [x] **Tahap 1:** Konfigurasi Flutter dan struktur folder
- [ ] **Tahap 2:** Splash screen, login, dan register
- [ ] **Tahap 3:** Home dan katalog customer
- [ ] **Tahap 4:** Detail alat dan form penyewaan
- [ ] **Tahap 5:** Checkout dan pembayaran
- [ ] **Tahap 6:** Pesanan, riwayat, dan profil
- [ ] **Tahap 7:** Dashboard admin
- [ ] **Tahap 8:** CRUD alat dan kategori
- [ ] **Tahap 9:** Verifikasi pembayaran dan pengembalian
- [ ] **Tahap 10:** Integrasi dan pengujian

## Troubleshooting

### Koneksi API Gagal

1. **Pastikan backend berjalan:**
   ```bash
   cd backend
   npm run dev
   ```

2. **Cek Base URL di `api_config.dart`**

3. **Test API dengan curl:**
   ```bash
   curl http://localhost:3000/api
   ```

### Build Error

1. **Clean build:**
   ```bash
   flutter clean
   flutter pub get
   ```

2. **Update Flutter:**
   ```bash
   flutter upgrade
   ```

### Hot Reload Tidak Bekerja

Tekan `r` di terminal atau gunakan IDE:
- **VS Code:** Ctrl/Cmd + S
- **Android Studio:** Ctrl/Cmd + \

## Package yang Digunakan

```yaml
dependencies:
  http: ^1.1.2                    # REST API client
  shared_preferences: ^2.2.2      # Local storage
  google_fonts: ^6.1.0           # Font Poppins
  image_picker: ^1.0.5           # Upload gambar
  cached_network_image: ^3.3.0   # Display gambar dari URL
  intl: ^0.19.0                  # Format tanggal
  provider: ^6.1.1               # State management
  flutter_spinkit: ^5.2.0        # Loading indicator
```

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Dart Documentation](https://dart.dev/guides)
- [Material Design](https://material.io/design)
- [Google Fonts](https://fonts.google.com/)

## Lisensi

ISC
