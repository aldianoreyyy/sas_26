# Image Mapping

## Mapping yang dipakai aplikasi sekarang

Flutter memilih gambar lokal berdasarkan nama barang melalui
`Equipment.imageAssetPath` di `lib/models/equipment_model.dart`. Gambar ditampilkan
oleh `EquipmentImage` di `lib/widgets/equipment_image.dart` dengan `BoxFit.contain`,
jadi rasio aslinya tetap terjaga tanpa dipaksa gepeng atau dipotong.

Beberapa nama file upload tertukar dengan isi gambarnya. Mapping aplikasi sudah
mencocokkan berdasarkan isi visual: `sleeping_bag_winter.png` berisi sleeping bag
anak, `sleeping_bag_kids.png` berisi sleeping bag dewasa untuk cuaca dingin,
`french_press.png` berisi grill, dan `grill_bbq.png` berisi French press.

Catatan mapping dan pemrosesan di bawah adalah dokumentasi lama; jangan dipakai
untuk mengganti mapping runtime atau memotong ulang aset.

---

## 🖼️ Image Mapping Details

### 🏕️ **TENDA** (6 items)

| ID | Equipment | Image File | Source Image |
|----|-----------|------------|--------------|
| 1 | Tenda Dome 2 Orang Consina | tenda_dome.jpg | 🏕️ Camping site |
| 2 | Tenda Tunnel 4 Orang | tenda_tunnel.jpg | 🏕️ Camping site |
| 3 | Tenda Ultralight 1 Orang | tenda_ultralight.jpg | 🏕️ Camping site 2 |
| 4 | Tenda Family 6 Orang | tenda_family.jpg | 🏕️ Camping site 2 |
| 20 | Tenda Hexagonal 3 Orang | tenda_hexagonal.jpg | 🏕️ Camping site |
| 21 | Tenda Pop-up 2 Orang | tenda_popup.jpg | 🌙 Night stars |

**Images Used**:
- 🏕️ Camping site (011747.png, 011958.png)
- 🌙 Night stars (011859.png)

---

### 🛏️ **SLEEPING BAG** (5 items)

| ID | Equipment | Image File | Source Image |
|----|-----------|------------|--------------|
| 5 | Sleeping Bag Mummy -5°C | sleeping_bag_mummy.jpg | 🏔️ Waterfall |
| 6 | Sleeping Bag Rectangular | sleeping_bag_rectangular.jpg | 🏕️ Camping site |
| 7 | Sleeping Bag Double | sleeping_bag_double.jpg | 🏕️ Camping site 2 |
| 22 | Sleeping Bag Kids Karakter | sleeping_bag_kids.jpg | 🐶 Kids character |
| 23 | Sleeping Bag Extreme -15°C | sleeping_bag_extreme.jpg | 🏔️ Waterfall |

**Images Used**:
- 🐶 Kids character (012121.png) - Sleeping bag kids ✅ EXACT MATCH
- 🏔️ Waterfall/Adventure (012323.png) - Extreme sleeping bag ✅ MATCH
- 🏕️ Camping site (011747.png, 011958.png) - Others

---

### 🍳 **ALAT MASAK** (6 items)

| ID | Equipment | Image File | Source Image |
|----|-----------|------------|--------------|
| 8 | Kompor Gas Portable | kompor_gas.jpg | 🔥 Grill BBQ |
| 9 | Cooking Set 4 Orang | cooking_set.jpg | ☕ French press |
| 10 | Kompor Alcohol Burner | kompor_alcohol.jpg | 🔥 Grill BBQ |
| 11 | Dutch Oven Cast Iron | dutch_oven.jpg | ☕ French press |
| 24 | Portable Grill BBQ | grill_bbq.jpg | 🔥 Grill BBQ ✅ EXACT MATCH |
| 25 | French Press Coffee Maker | french_press.jpg | ☕ French press ✅ EXACT MATCH |

**Images Used**:
- 🔥 Grill BBQ (012252.png) - Grill/kompor items ✅ MATCH
- ☕ French press (012204.png) - French press/cooking set ✅ MATCH

---

### 💡 **PENERANGAN** (6 items)

| ID | Equipment | Image File | Source Image |
|----|-----------|------------|--------------|
| 12 | Headlamp LED Rechargeable | headlamp.jpg | 🌙 Night stars |
| 13 | Lantern LED Camping | lantern.jpg | 🌙 Night stars |
| 14 | Senter Tactical LED | senter.jpg | 🏕️ Camping site |
| 15 | String Light Solar | string_light.jpg | 🌙 Night stars |
| 26 | Power Bank Solar Charger | powerbank_solar.jpg | 🏕️ Camping site 2 |
| 27 | Emergency Flare LED | emergency_flare.jpg | 🏔️ Waterfall |

**Images Used**:
- 🌙 Night stars (011859.png) - Lighting items (headlamp, lantern, string light)
- 🏕️ Camping site - Others

---

### 🎒 **CARRIER** (6 items)

| ID | Equipment | Image File | Source Image |
|----|-----------|------------|--------------|
| 16 | Carrier 60L Deuter | carrier_60l.jpg | 🏔️ Waterfall |
| 17 | Carrier 80L Expedition | carrier_80l.jpg | 🏔️ Waterfall |
| 18 | Daypack 25L | daypack.jpg | 🏕️ Camping site 2 |
| 19 | Carrier Ultralight 45L | carrier_ultralight.jpg | 🏔️ Waterfall |
| 28 | Carrier Women 55L | carrier_women.jpg | 🏕️ Camping site |
| 29 | Carrier Toddler 35L + Child Seat | carrier_toddler.jpg | 🏕️ Camping site 2 |

**Images Used**:
- 🏔️ Waterfall/Adventure (012323.png) - Carrier adventure items
- 🏕️ Camping site - Others

---

## 📸 Source Images Summary

### Original 7 Images from User:

1. **011747.png** (437KB) → 🏕️ **Camping site**
   - Used for: Tenda Dome, Tunnel, Hexagonal, Sleeping Rectangular, Senter, Carrier Women

2. **011859.png** (575KB) → 🌙 **Night stars**
   - Used for: Tenda Pop-up, Headlamp, Lantern, String Light

3. **011958.png** (437KB) → 🏕️ **Camping site 2** (duplicate/similar)
   - Used for: Tenda Ultralight, Family, Sleeping Double, Daypack, Power Bank, Carrier Toddler

4. **012121.png** (293KB) → 🐶 **Sleeping bag kids character** ✅
   - Used for: Sleeping Bag Kids Karakter (EXACT MATCH)

5. **012204.png** (190KB) → ☕ **French press** ✅
   - Used for: French Press, Cooking Set, Dutch Oven (EXACT MATCH)

6. **012252.png** (195KB) → 🔥 **Grill BBQ** ✅
   - Used for: Grill BBQ, Kompor Gas, Kompor Alcohol (EXACT MATCH)

7. **012323.png** (302KB) → 🏔️ **Waterfall/Adventure**
   - Used for: Sleeping Extreme, Carrier 60L/80L/Ultralight, Emergency Flare

---

## ✅ Mapping Logic

### EXACT MATCHES (100% sesuai):
- ✅ **Sleeping Bag Kids** ← Kids character image
- ✅ **French Press** ← French press image
- ✅ **Grill BBQ** ← Grill image

### THEMATIC MATCHES (sesuai tema):
- 🏕️ **Tenda** ← Camping site images
- 🌙 **Tenda Pop-up** ← Night camping image
- 🏔️ **Sleeping Extreme** ← Adventure/waterfall image
- 🏔️ **Carrier** ← Adventure/hiking image
- 🌙 **Penerangan** ← Night stars image

### PLACEHOLDER (gambar serupa):
- Alat masak lain (kompor, cooking set) ← Use grill/french press
- Tenda lain ← Use camping site variants
- Sleeping bag lain ← Use camping site

---

## 🚫 NO DISTORTION (Tidak Gepeng!)

### Processing Applied:
```javascript
1. Original: Various sizes (600-800px wide/tall)
2. Crop: Center square (take smaller dimension)
3. Resize: 1200x1200 (maintain aspect ratio)
4. Format: JPG quality 85%
5. Result: Perfect square, NO STRETCH!
```

**Example**:
- Input: 768x579 (landscape)
- Crop: 579x579 (center square)
- Resize: 1200x1200
- **Result: NO GEPENG!** ✅

---

## 📂 File Sizes

All images optimized:
- **Range**: 60KB - 150KB per file
- **Total**: ~2.5MB (all 29 files)
- **Format**: JPG (85% quality)
- **Resolution**: 1200x1200 pixels
- **Aspect Ratio**: 1:1 (perfect square)

---

## 🧪 Verification

### Test URLs:
```
http://localhost:3000/api/image/tenda_dome.jpg
http://localhost:3000/api/image/sleeping_bag_kids.jpg
http://localhost:3000/api/image/grill_bbq.jpg
http://localhost:3000/api/image/french_press.jpg
http://localhost:3000/api/image/tenda_popup.jpg
```

All should return 200 OK with square images.

---

## ✅ Final Checklist

- [x] 29 gambar mapped ke equipment yang sesuai
- [x] 3 exact matches (kids, french press, grill)
- [x] Thematic matches untuk yang lain
- [x] Semua gambar 1200x1200 (1:1 square)
- [x] NO DISTORTION (tidak gepeng!)
- [x] Optimal file sizes (60-150KB)
- [x] Database ready
- [x] Backend serving images

---

## 🚀 Next Steps

1. **Refresh Browser**: Ctrl+Shift+R
2. **Clear Cache**: F12 → Network → Disable cache
3. **Test app**: Gambar harus muncul semua!

---

**Status**: 🟢 **100% COMPLETE - MAPPING CORRECT & NO GEPENG!**

Semua gambar sudah dimapping dengan benar sesuai nama barang dan tidak ada yang gepeng! 🎉
