-- ==========================================================
-- Pertemuan 6: Mengisi & Mengubah Data (DML) Studi Kasus Koperasi
-- Nama : Rizaldo Kurniawan | NIM : 25430052
-- ==========================================================

USE kopma_052;
SET SESSION sql_safe_updates = 1;

-- Reset data agar skrip idempoten (urutan anak -> induk)
DELETE FROM detail_penjualan WHERE id_detail_penjualan > 0;
DELETE FROM penjualan WHERE id_penjualan > 0;
DELETE FROM barang WHERE id_barang > 0;
DELETE FROM petugas WHERE id_petugas > 0;
DELETE FROM anggota WHERE id_anggota > 0;

ALTER TABLE detail_penjualan AUTO_INCREMENT = 1;
ALTER TABLE penjualan AUTO_INCREMENT = 1;
ALTER TABLE barang AUTO_INCREMENT = 1;
ALTER TABLE petugas AUTO_INCREMENT = 1;
ALTER TABLE anggota AUTO_INCREMENT = 1;

-- 1. Pengisian Tabel Induk: anggota (6 baris)
INSERT INTO anggota (nim_anggota, nama_anggota, prodi_anggota, poin_loyalitas_anggota) VALUES
('25430052', 'Rizaldo Kurniawan', 'Ilmu Komputer', 45),
('25430011', 'Nadia Putri Maharani', 'Ilmu Komputer', 30),
('25430019', 'Dimas Pratama Wijaya', 'Sistem Informasi', 15),
('25430027', 'Siti Nurhaliza', 'Manajemen', 60),
('25430034', 'Bagas Saputra', 'Akuntansi', 10),
('25430048', 'Aulia Rahmawati', 'Ilmu Komputer', 25);

-- 2. Pengisian Tabel Induk: petugas (5 baris)
INSERT INTO petugas (nama_petugas, jabatan_petugas) VALUES
('Rina Marlina', 'Kasir Utama'),
('Fajar Nugroho', 'Kasir Shift Sore'),
('Hendra Kusuma', 'Admin Gudang'),
('Dewi Sartika', 'Bendahara Koperasi'),
('Arif Hidayat', 'Supervisor Operasional');

-- 3. Pengisian Tabel Induk: barang (6 baris)
INSERT INTO barang (nama_barang, harga_barang, stok_barang) VALUES
('Buku Tulis Kampus 58 Lembar', 6500.00, 150),
('Pulpen Gel Hitam 0.5mm', 3500.00, 200),
('Map Plastik Kancing F4', 4000.00, 120),
('Air Mineral Botol 600ml', 4000.00, 180),
('Roti Cokelat Kemasan', 5500.00, 90),
('Kertas HVS A4 70gsm (1 Rim)', 52000.00, 40);

-- 4. Pengisian Tabel Transaksi: penjualan (5 baris pada 3 tanggal berbeda)
INSERT INTO penjualan (id_anggota, id_petugas, tanggal_penjualan) VALUES
(1, 1, '2026-12-01 09:15:00'),
(2, 1, '2026-12-01 10:40:00'),
(3, 2, '2026-12-03 14:20:00'),
(4, 2, '2026-12-05 11:05:00'),
(1, 1, '2026-12-05 15:30:00');

-- 5. Pengisian Tabel Detail: detail_penjualan (salin harga dari tabel barang)
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 1, id_barang, 3, harga_barang FROM barang WHERE id_barang = 1;

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 1, id_barang, 2, harga_barang FROM barang WHERE id_barang = 2;

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 2, id_barang, 1, harga_barang FROM barang WHERE id_barang = 6;

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 3, id_barang, 4, harga_barang FROM barang WHERE id_barang = 4;

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 4, id_barang, 2, harga_barang FROM barang WHERE id_barang = 5;

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 5, id_barang, 5, harga_barang FROM barang WHERE id_barang = 3;

-- 6. Simulasi UPDATE aman (mematuhi sql_safe_updates = 1 dengan kolom kunci)
UPDATE barang
SET stok_barang = stok_barang - 3
WHERE id_barang = 1;

UPDATE barang
SET harga_barang = ROUND(harga_barang * 1.05, -2)
WHERE id_barang IN (4, 5);

UPDATE anggota
SET poin_loyalitas_anggota = poin_loyalitas_anggota + 10
WHERE id_anggota = 1;

-- 7. Verifikasi Jumlah Baris & Data
SELECT 'anggota' AS tabel, COUNT(*) AS jumlah_baris FROM anggota
UNION ALL
SELECT 'petugas', COUNT(*) FROM petugas
UNION ALL
SELECT 'barang', COUNT(*) FROM barang
UNION ALL
SELECT 'penjualan', COUNT(*) FROM penjualan
UNION ALL
SELECT 'detail_penjualan', COUNT(*) FROM detail_penjualan;

SELECT * FROM detail_penjualan;