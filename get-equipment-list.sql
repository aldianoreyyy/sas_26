-- Query to get all equipment
SELECT id, nama_alat, gambar, kategori_id 
FROM equipment 
ORDER BY kategori_id, id;
