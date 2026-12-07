# 📸 Panduan Upload Gambar Equipment

## 🎯 Tujuan
Mengganti gambar dari Unsplash dengan gambar lokal yang sesuai dengan nama equipment, dan **aspect ratio tidak gepeng** (terjaga).

---

## 📂 Lokasi Folder Images
```
backend/assets/images/equipment/
```

---

## 📝 Daftar Gambar yang Harus Di-Upload

### 🏕️ Tenda (6 gambar)
1. `tenda_dome.jpg` - Tenda Dome 2 Orang Consina (seperti gambar 1 yang kamu upload)
2. `tenda_tunnel.jpg` - Tenda Tunnel 4 Orang
3. `tenda_ultralight.jpg` - Tenda Ultralight 1 Orang
4. `tenda_family.jpg` - Tenda Family 6 Orang
5. `tenda_hexagonal.jpg` - Tenda Hexagonal 3 Orang
6. `tenda_popup.jpg` - Tenda Pop-up 2 Orang (seperti gambar 2 yang kamu upload)

### 🛏️ Sleeping Bag (5 gambar)
7. `sleeping_bag_mummy.jpg` - Sleeping Bag Mummy -5°C (sleeping bag hijau tentara)
8. `sleeping_bag_rectangular.jpg` - Sleeping Bag Rectangular
9. `sleeping_bag_double.jpg` - Sleeping Bag Double
10. `sleeping_bag_kids.jpg` - Sleeping Bag Kids Karakter (seperti gambar 3 yang kamu upload)
11. `sleeping_bag_extreme.jpg` - Sleeping Bag Extreme -15°C

### 🍳 Alat Masak (6 gambar)
12. `kompor_gas.jpg` - Kompor Gas Portable
13. `cooking_set.jpg` - Cooking Set 4 Orang
14. `kompor_alcohol.jpg` - Kompor Alcohol Burner
15. `dutch_oven.jpg` - Dutch Oven Cast Iron
16. `grill_bbq.jpg` - Portable Grill BBQ (seperti gambar 4 yang kamu upload)
17. `french_press.jpg` - French Press Coffee Maker (seperti gambar 5 yang kamu upload)

### 💡 Penerangan (6 gambar)
18. `headlamp.jpg` - Headlamp LED Rechargeable
19. `lantern.jpg` - Lantern LED Camping
20. `senter.jpg` - Senter Tactical LED
21. `string_light.jpg` - String Light Solar
22. `powerbank_solar.jpg` - Power Bank Solar Charger
23. `emergency_flare.jpg` - Emergency Flare LED

### 🎒 Carrier (6 gambar)
24. `carrier_60l.jpg` - Carrier 60L Deuter
25. `carrier_80l.jpg` - Carrier 80L Expedition
26. `daypack.jpg` - Daypack 25L
27. `carrier_ultralight.jpg` - Carrier Ultralight 45L
28. `carrier_women.jpg` - Carrier Women 55L
29. `carrier_toddler.jpg` - Carrier Toddler 35L + Child Seat

---

## ⚙️ Spesifikasi Gambar

### Format:
- ✅ **JPG** atau **PNG**
- ✅ Nama file **HARUS PERSIS** seperti di atas (lowercase, underscore)

### Resolusi Rekomendasi:
- **Minimum**: 800x800px
- **Optimal**: 1200x1200px atau 1920x1080px
- **Aspect Ratio**: **1:1 (square)** atau **4:3** atau **16:9**
- ⚠️ **JANGAN** gepeng (stretched) - gunakan crop, bukan resize

### Ukuran File:
- Maksimum: 2MB per gambar
- Recommended: 300KB - 800KB (compressed)

---

## 🚀 Langkah-Langkah Upload

### Metode 1: Manual Copy (RECOMMENDED)
1. Buka folder: `c:\Users\ASUS\OneDrive\文档\ALDIANO\sas_26\backend\assets\images\equipment\`
2. Copy-paste 29 gambar dengan nama file yang PERSIS sesuai daftar di atas
3. Pastikan gambar tidak gepeng (aspect ratio terjaga)
4. Run script update database:
   ```bash
   cd backend
   npx ts-node update-image-paths.ts
   ```
5. Restart backend:
   ```bash
   npm run dev
   ```
6. Test di browser - semua gambar harus muncul!

### Metode 2: Gunakan Gambar yang Sudah Kamu Upload
Dari 5 gambar yang kamu kirim:
1. **Gambar 1 (Tenda Orange/Abu)** → save as `tenda_dome.jpg`
2. **Gambar 2 (Tenda Biru)** → save as `tenda_popup.jpg`
3. **Gambar 3 (Sleeping Bag Karakter)** → pilih salah satu karakter → save as `sleeping_bag_kids.jpg`
4. **Gambar 4 (Grill BBQ Merah)** → save as `grill_bbq.jpg`
5. **Gambar 5 (French Press)** → save as `french_press.jpg`

Untuk 24 gambar lainnya, cari gambar yang sesuai atau gunakan placeholder dulu.

---

## 🔧 Setelah Upload

### 1. Update Database
```bash
cd backend
npx ts-node update-image-paths.ts
```

Output yang diharapkan:
```
✅ ID 1: tenda_dome.jpg
✅ ID 2: tenda_tunnel.jpg
...
✅ All image paths updated to local files!
```

### 2. Restart Backend
```bash
# Stop backend (Ctrl+C)
npm run dev
```

### 3. Test di Browser
1. Refresh app
2. Buka home screen
3. Scroll ke equipment list
4. **Semua gambar harus muncul!**

### 4. Test Image URL
Buka browser, coba akses:
```
http://localhost:3000/api/image/tenda_dome.jpg
```
Harus muncul gambar tenda dome!

---

## 🎨 Tips Agar Gambar Tidak Gepeng

### 1. Gunakan Aspect Ratio yang Benar
- **Square (1:1)**: 800x800, 1200x1200 ✅ TERBAIK untuk equipment cards
- **4:3**: 1200x900, 1600x1200 ✅ OK
- **16:9**: 1920x1080 ⚠️ Bisa gepeng di card square

### 2. Crop, Jangan Resize
- ❌ Jangan resize 1920x1080 → 800x800 (akan gepeng!)
- ✅ Crop bagian tengah 1920x1080 → ambil 1080x1080 → resize ke 800x800

### 3. Gunakan Tools
- **Online**: iloveimg.com/crop-image
- **Photoshop**: Canvas 1:1, place image, crop
- **Windows**: Photos app → Aspect ratio → 1:1

---

## 🐛 Troubleshooting

### Gambar Tidak Muncul
1. Check nama file: harus **PERSIS** (lowercase, underscore)
2. Check lokasi: harus di `backend/assets/images/equipment/`
3. Check format: harus JPG atau PNG
4. Restart backend
5. Clear browser cache (Ctrl+Shift+R)

### Gambar Masih Gepeng
1. Check aspect ratio original image
2. Crop manual ke 1:1 sebelum upload
3. Jangan gunakan "stretch to fill" - gunakan "cover" atau "contain"

### Gambar Tidak Load di Flutter Web
1. Check backend log - ada error?
2. Test URL langsung: `http://localhost:3000/api/image/[filename]`
3. Check CORS - sudah enable di app.ts
4. Check file permission - readable?

---

## ✅ Verification Checklist

Setelah upload semua gambar:

- [ ] 29 gambar uploaded ke `backend/assets/images/equipment/`
- [ ] Semua nama file PERSIS sesuai daftar
- [ ] Aspect ratio 1:1 atau maksimal 4:3
- [ ] Run `update-image-paths.ts` - success
- [ ] Backend restarted
- [ ] Test URL: `http://localhost:3000/api/image/tenda_dome.jpg` - muncul gambar
- [ ] App refreshed - semua gambar muncul
- [ ] Tidak ada gambar gepeng
- [ ] Loading smooth, no errors

---

## 📊 Status Gambar

### Sudah Ada (dari kamu):
- ✅ tenda_dome.jpg (gambar 1)
- ✅ tenda_popup.jpg (gambar 2)
- ✅ sleeping_bag_kids.jpg (gambar 3)
- ✅ grill_bbq.jpg (gambar 4)
- ✅ french_press.jpg (gambar 5)

### Masih Perlu (24 gambar):
- ⏳ Semua gambar lainnya

**Progress: 5/29 (17%)**

---

## 🎯 Next Steps

1. **URGENT**: Upload 5 gambar yang sudah ada (rename sesuai daftar)
2. Cari/foto 24 gambar equipment lainnya
3. Edit/crop ke aspect ratio 1:1
4. Upload semua ke folder `backend/assets/images/equipment/`
5. Run update script
6. Test!

---

**Happy Uploading! 🚀**

Jika ada pertanyaan atau kendala, let me know!
