# 🔧 Troubleshooting - Gambar Hilang

## ✅ Quick Check

### 1. Test Images di Browser Langsung
Buka browser, coba akses URL ini satu-satu:

```
http://localhost:3000/api/image/tenda_dome.jpg
http://localhost:3000/api/image/tenda_popup.jpg
http://localhost:3000/api/image/sleeping_bag_kids.jpg
http://localhost:3000/api/image/grill_bbq.jpg
http://localhost:3000/api/image/french_press.jpg
```

**Expected**: Gambar harus muncul di browser

**Jika gambar MUNCUL** → Backend OK, masalah di Flutter
**Jika gambar TIDAK MUNCUL** → Backend issue

---

### 2. Test dengan HTML Page
Buka: `http://localhost:3000/test-images`

Harus muncul grid 7 gambar dengan status OK/ERROR.

---

### 3. Check Flutter App
Buka app di browser, buka **Developer Console** (F12), lihat tab **Console** dan **Network**.

Cari error message atau failed requests.

---

## 🐛 Common Issues & Solutions

### Issue 1: "gambarnya ko ilang" tapi backend OK

**Penyebab**: Cached_network_image masih cache gambar lama dari Unsplash

**Solusi**:
1. **Hard Refresh**: Ctrl+Shift+R (clear cache + reload)
2. **Clear Browser Cache**: 
   - Chrome: F12 → Network tab → Disable cache
   - Atau: Settings → Privacy → Clear browsing data
3. **Clear Flutter cache**:
   ```bash
   flutter clean
   flutter pub get
   flutter run -d chrome
   ```

---

### Issue 2: Gambar URL benar tapi "Failed to load"

**Penyebab**: CORS atau network issue

**Solusi**:
1. Check backend logs (ada error?)
2. Check Network tab di browser DevTools
3. Pastikan backend running: `http://localhost:3000/`

---

### Issue 3: Gambar lama masih muncul

**Penyebab**: Browser/Flutter cache

**Solusi**: 
Model sudah ditambah cache buster `?v=timestamp`
Restart Flutter app:
```bash
# Stop current Flutter process
# Then run:
flutter run -d chrome
```

---

### Issue 4: "404 Not Found" untuk image

**Penyebab**: File tidak ada atau path salah

**Solusi**:
1. Check folder: `backend/assets/images/equipment/`
2. Pastikan 29 file ada
3. Nama file lowercase & exact match
4. Run: `Get-ChildItem backend/assets/images/equipment`

---

## 🔍 Diagnostic Commands

### 1. Check Images in Folder
```powershell
Get-ChildItem backend/assets/images/equipment | Select Name, Length
```
Should show 29 files.

### 2. Test Backend Image Serving
```powershell
Invoke-WebRequest http://localhost:3000/api/image/tenda_dome.jpg -UseBasicParsing
```
Should return 200 OK with image data.

### 3. Check Database
```bash
cd backend
npx ts-node -e "import pool from './src/config/database'; (async()=>{const [rows]=await pool.query('SELECT id,nama_alat,gambar FROM equipment WHERE id IN (1,20,21,22,23,24,25)');console.log(rows);process.exit(0);})()"
```
Should show local filenames (not Unsplash URLs).

### 4. Check API Response
```powershell
(Invoke-WebRequest http://localhost:3000/api/equipment/1 -UseBasicParsing).Content | ConvertFrom-Json
```
Check `gambar` field → should be `tenda_dome.jpg` (not http URL).

---

## 🚀 Force Refresh - Complete Reset

If nothing works, do complete reset:

### 1. Stop Everything
```bash
# Stop Flutter (Ctrl+C di terminal)
# Backend akan auto-running (nodemon)
```

### 2. Clear All Caches
```bash
# Flutter
flutter clean
rm -rf .dart_tool build

# Browser
# Close Chrome completely, reopen
```

### 3. Restart Backend
```bash
cd backend
# Kill process if needed
npm run dev
```

### 4. Restart Flutter
```bash
flutter pub get
flutter run -d chrome --web-renderer html
```

### 5. Hard Refresh Browser
```
Ctrl + Shift + R
atau
F12 → Network → Disable cache → Reload
```

---

## 📸 Expected Behavior

### Correct Image URLs in App:
```
http://localhost:3000/api/image/tenda_dome.jpg?v=1234567890
http://localhost:3000/api/image/tenda_popup.jpg?v=1234567891
...
```

(dengan timestamp untuk cache busting)

### Image Loading Flow:
1. Flutter calls: `equipment.imageUrl`
2. Model generates: `http://localhost:3000/api/image/[filename]?v=[timestamp]`
3. CachedNetworkImage loads from URL
4. Backend serves from: `backend/assets/images/equipment/[filename]`
5. Image displays in app

---

## ✅ Verification Steps

After troubleshooting:

1. [ ] Test URL di browser → gambar muncul
2. [ ] Test HTML page → 7 gambar OK
3. [ ] Check console → no errors
4. [ ] Check Network tab → images loading (200 OK)
5. [ ] App displays images correctly
6. [ ] Images not distorted (square, 1:1)

---

## 📞 Still Not Working?

Jika masih hilang, coba:

1. **Screenshot console errors** (F12 → Console tab)
2. **Screenshot Network tab** (F12 → Network, filter: image)
3. **Check backend logs**: Lihat terminal backend ada error?
4. **Verify file permissions**: File bisa dibaca?

Kemungkinan issues:
- File permission issue (Windows)
- Antivirus blocking
- Port conflict
- Path encoding issue (Chinese chars in path)

---

## 🎯 Quick Fix (90% Cases)

Paling sering masalahnya cache. Coba ini:

1. **Stop Flutter** (Ctrl+C)
2. **Clear cache**: `flutter clean`
3. **Restart**: `flutter run -d chrome`
4. **Hard refresh**: Ctrl+Shift+R di browser
5. **Check**: `http://localhost:3000/api/image/tenda_dome.jpg`

Jika step 5 muncul gambar, berarti backend OK.
Tinggal refresh app sampai Flutter load gambar baru.

---

**Made by**: Kiro AI
**Status**: Ready to debug! 🔧
