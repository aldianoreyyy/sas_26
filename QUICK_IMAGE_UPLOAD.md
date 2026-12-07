# ⚡ Quick Start - Upload Gambar Equipment

## 🎯 Tujuan
Ganti gambar dari Unsplash ke gambar lokal yang kamu upload. Gambar **tidak akan gepeng** (aspect ratio terjaga).

---

## 🚀 3 Langkah Mudah

### 1️⃣ Upload 5 Gambar yang Sudah Ada
Copy 5 gambar yang kamu kirim ke folder ini dengan nama **PERSIS**:

**Folder**: `c:\Users\ASUS\OneDrive\文档\ALDIANO\sas_26\backend\assets\images\equipment\`

**Rename gambar**:
- Gambar tenda orange → `tenda_dome.jpg`
- Gambar tenda biru → `tenda_popup.jpg`
- Gambar sleeping bag karakter → pilih 1 → `sleeping_bag_kids.jpg`
- Gambar grill BBQ merah → `grill_bbq.jpg`
- Gambar french press → `french_press.jpg`

**⚠️ PENTING**: 
- Nama file harus **LOWERCASE** dan **PERSIS** seperti di atas
- Format: `.jpg` atau `.png`
- Aspect ratio: **1:1 (square) TERBAIK** - crop dulu jika perlu!

---

### 2️⃣ Update Database
Buka PowerShell/Terminal di folder `backend`, jalankan:

```bash
npx ts-node update-image-paths.ts
```

Harus muncul:
```
✅ ID 1: tenda_dome.jpg
✅ ID 21: tenda_popup.jpg
✅ ID 22: sleeping_bag_kids.jpg
✅ ID 24: grill_bbq.jpg
✅ ID 25: french_press.jpg
...
✅ All image paths updated!
```

---

### 3️⃣ Test!
1. Backend sudah auto-restart ✅
2. Refresh browser (Ctrl+R)
3. Lihat equipment - **5 gambar harus muncul!**

---

## 🧪 Test Image URL
Buka browser, coba:
```
http://localhost:3000/api/image/tenda_dome.jpg
```
Harus muncul gambar tenda dome!

---

## 📸 Upload Sisanya (Optional)
24 gambar lainnya bisa di-upload nanti dengan cara yang sama.

Daftar lengkap ada di: `UPLOAD_IMAGES_GUIDE.md`

---

## 🎨 Tips Agar Tidak Gepeng

**Aspect Ratio Terbaik**: **1:1 (Square)**
- 800x800px ✅
- 1200x1200px ✅
- 1920x1080 → crop jadi 1080x1080 ✅

**Jangan**:
- ❌ Resize paksa 1920x1080 jadi 800x800 (gepeng!)
- ❌ Stretch image

**Gunakan**:
- ✅ Crop ke square dulu
- ✅ Resize setelah crop
- ✅ Tools: iloveimg.com/crop-image

---

## ✅ Checklist

- [ ] 5 gambar copied ke `backend/assets/images/equipment/`
- [ ] Nama file PERSIS (lowercase, .jpg)
- [ ] Run `update-image-paths.ts` - success
- [ ] Test URL `http://localhost:3000/api/image/tenda_dome.jpg` - muncul
- [ ] Refresh app - 5 gambar muncul
- [ ] Tidak gepeng

---

**SELESAI!** 🎉

Untuk 24 gambar lainnya, ulangi langkah yang sama.
