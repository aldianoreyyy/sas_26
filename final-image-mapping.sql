-- CAMPRENT - Final Image Mapping
-- Update semua equipment dengan gambar yang sesuai

-- KATEGORI TENDA (6 items)
UPDATE equipment SET gambar = 'Cuplikan layar 2026-12-07 011747.png' WHERE id = 1;  -- Tenda Dome 2 Orang
UPDATE equipment SET gambar = 'image copy 20.png' WHERE id = 2;  -- Tenda Tunnel 4 Orang
UPDATE equipment SET gambar = 'image copy 22.png' WHERE id = 3;  -- Tenda Camping Keluarga
UPDATE equipment SET gambar = 'image copy 19.png' WHERE id = 4;  -- Tenda Ultralight (kuning)
UPDATE equipment SET gambar = 'image copy 21.png' WHERE id = 20; -- Tenda Hammock (orange)
UPDATE equipment SET gambar = 'temp_camping_site2.png' WHERE id = 21; -- Tenda Bivvy (blue tent di lapangan)

-- KATEGORI SLEEPING BAG (5 items)
UPDATE equipment SET gambar = 'image copy 16.png' WHERE id = 5;  -- Sleeping Bag Dewasa (blue mummy)
UPDATE equipment SET gambar = 'Cuplikan layar 2026-12-07 012121.png' WHERE id = 6;  -- Sleeping Bag Anak (colorful kids)
UPDATE equipment SET gambar = 'Cuplikan layar 2026-12-07 011958.png' WHERE id = 7;  -- Sleeping Bag Winter (green-grey military style)
UPDATE equipment SET gambar = 'image copy 18.png' WHERE id = 22; -- Sleeping Bag Mummy (green rectangular)
UPDATE equipment SET gambar = 'image copy 17.png' WHERE id = 23; -- Sleeping Bag Double (green open)

-- KATEGORI ALAT MASAK (6 items)
UPDATE equipment SET gambar = 'image.png' WHERE id = 8;  -- Kompor Portable (black portable stove)
UPDATE equipment SET gambar = 'image copy.png' WHERE id = 9;  -- Set Peralatan Masak (cookware set)
UPDATE equipment SET gambar = 'image copy 3.png' WHERE id = 10; -- Cooler Box 50L (dutch oven/pot)
UPDATE equipment SET gambar = 'image copy 2.png' WHERE id = 11; -- Water Jug 10L (kompor silver)
UPDATE equipment SET gambar = 'Cuplikan layar 2026-12-07 012252.png' WHERE id = 24; -- Portable Grill BBQ (red grill)
UPDATE equipment SET gambar = 'Cuplikan layar 2026-12-07 012204.png' WHERE id = 25; -- French Press Coffee Maker

-- KATEGORI PENERANGAN (6 items)
UPDATE equipment SET gambar = 'image copy 13.png' WHERE id = 12; -- Lampu Lentera LED (collapsible lantern)
UPDATE equipment SET gambar = 'image copy 12.png' WHERE id = 13; -- Headlamp 500 Lumens (black headlamp)
UPDATE equipment SET gambar = 'image copy 14.png' WHERE id = 14; -- Senter Taktis (tactical flashlight)
UPDATE equipment SET gambar = 'image copy 15.png' WHERE id = 15; -- Lampu Gantung Solar (solar string lights)
UPDATE equipment SET gambar = 'image copy 10.png' WHERE id = 26; -- Power Bank 20000mAh (solar power bank orange)
UPDATE equipment SET gambar = 'image copy 11.png' WHERE id = 27; -- Solar Panel Charger (red flashlights - backup untuk solar)

-- KATEGORI CARRIER (6 items)
UPDATE equipment SET gambar = 'image copy 7.png' WHERE id = 16; -- Carrier 60L (blue-red large backpack)
UPDATE equipment SET gambar = 'image copy 8.png' WHERE id = 17; -- Daypack 30L (blue daypack)
UPDATE equipment SET gambar = 'image copy 6.png' WHERE id = 18; -- Tas Gunung 80L (red large carrier)
UPDATE equipment SET gambar = 'image copy 9.png' WHERE id = 19; -- Dry Bag Waterproof (black waterproof backpack)
UPDATE equipment SET gambar = 'image copy 5.png' WHERE id = 28; -- Carrier Baby (car seat)
UPDATE equipment SET gambar = 'image copy 4.png' WHERE id = 29; -- Trolley Bag Camping (maroon backpack)

-- Verifikasi mapping
SELECT id, nama_alat, gambar, kategori_id FROM equipment ORDER BY kategori_id, id;
