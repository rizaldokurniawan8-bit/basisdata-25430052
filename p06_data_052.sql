-- ==========================================================
-- Pertemuan 6: Milestone Proyek Toko Daring Pakaian (DML)
-- Nama : Rizaldo Kurniawan | NIM : 25430052 (P = 8)
-- ==========================================================

USE toko_052;
SET SESSION sql_safe_updates = 1;

-- Reset data agar skrip idempoten (urutan anak -> induk)
DELETE FROM detail_pesanan WHERE id_detail_pesanan > 0;
DELETE FROM pesanan WHERE id_pesanan > 0;
DELETE FROM pakaian WHERE id_pakaian > 0;
DELETE FROM petugas WHERE id_petugas > 0;
DELETE FROM pelanggan WHERE id_pelanggan > 0;

ALTER TABLE detail_pesanan AUTO_INCREMENT = 1;
ALTER TABLE pesanan AUTO_INCREMENT = 1;
ALTER TABLE pakaian AUTO_INCREMENT = 1;
ALTER TABLE petugas AUTO_INCREMENT = 1;
ALTER TABLE pelanggan AUTO_INCREMENT = 1;

-- 1. Tabel Induk: pelanggan (8 baris >= 5)
INSERT INTO pelanggan (nama_pelanggan, no_hp_pelanggan, alamat_pelanggan) VALUES
('Rizaldo Kurniawan', '081272005201', 'Jl. Ki Hajar Dewantara No. 15, Metro Timur, Kota Metro'),
('Alya Salsabila', '081369005202', 'Jl. ZA Pagar Alam No. 42, Kedaton, Bandar Lampung'),
('Reza Pahlevi', '082181005203', 'Jl. Ahmad Yani No. 88, Pringsewu Barat, Pringsewu'),
('Intan Permatasari', '085267005204', 'Jl. Jenderal Sudirman No. 19, Metro Pusat, Kota Metro'),
('Galih Prakoso', '085788005205', 'Jl. Lintas Sumatera KM 12, Natar, Lampung Selatan'),
('Nabila Khairunnisa', '087899005206', 'Jl. Raden Intan No. 104, Tanjung Karang, Bandar Lampung'),
('Taufik Hidayatullah', '089611005207', 'Jl. Soekarno Hatta No. 31, Kotabumi, Lampung Utara'),
('Citra Lestari', '081922005208', 'Jl. Pattimura No. 07, Metro Utara, Kota Metro');

-- 2. Tabel Induk: petugas (6 baris >= 5)
INSERT INTO petugas (nama_petugas, jabatan_petugas) VALUES
('Anisa Rahma', 'Admin Pesanan'),
('Bima Sakti', 'Staf Gudang & Packing'),
('Dina Mariana', 'Kasir & Verifikasi Bayar'),
('Eko Prasetyo', 'Koordinator Pengiriman'),
('Fitri Handayani', 'Customer Service'),
('Gilang Ramadhan', 'Supervisor Operasional');

-- 3. Tabel Induk: pakaian (10 baris >= 5)
INSERT INTO pakaian (nama_pakaian, kategori_pakaian, ukuran_pakaian, harga_pakaian, stok_pakaian) VALUES
('Kaos Polos Cotton Combed 30s', 'Kaos', 'M', 75000.00, 150),
('Kaos Oversize Streetwear', 'Kaos', 'L', 95000.00, 130),
('Kemeja Flanel Kotak Kasual', 'Kemeja', 'L', 165000.00, 100),
('Kemeja Linen Lengan Pendek', 'Kemeja', 'M', 150000.00, 110),
('Jaket Denim Klasik', 'Jaket', 'XL', 275000.00, 80),
('Hoodie Fleece Polos', 'Hoodie', 'L', 210000.00, 95),
('Celana Chino Slim Fit', 'Celana', 'M', 185000.00, 120),
('Celana Cargo Panjang', 'Celana', 'L', 220000.00, 90),
('Blouse Katun Motif Floral', 'Atasan Wanita', 'S', 135000.00, 105),
('Midi Dress Rayon Polos', 'Dress', 'M', 195000.00, 85);

-- 4. Tabel Transaksi: pesanan (80 baris = 10 x P, tersebar di 5 tanggal berbeda)
INSERT INTO pesanan (id_pelanggan, id_petugas, tanggal_pesanan, diskon_pesanan, status_pesanan, jasa_kirim_pesanan, no_resi_pesanan) VALUES
-- Tanggal 1: 2026-12-01 (ID 1 - 16)
(1, 1, '2026-12-01 08:10:00', 8, 'Selesai', 'JNE Reguler', 'RESI-052-0001'),
(2, 1, '2026-12-01 08:45:00', 0, 'Selesai', 'J&T Express', 'RESI-052-0002'),
(3, 3, '2026-12-01 09:20:00', 8, 'Selesai', 'SiCepat BEST', 'RESI-052-0003'),
(4, 1, '2026-12-01 10:05:00', 0, 'Selesai', 'Anteraja', 'RESI-052-0004'),
(5, 3, '2026-12-01 10:40:00', 8, 'Selesai', 'JNE Reguler', 'RESI-052-0005'),
(6, 4, '2026-12-01 11:15:00', 0, 'Selesai', 'J&T Express', 'RESI-052-0006'),
(7, 1, '2026-12-01 12:00:00', 8, 'Selesai', 'Pos Kilat', 'RESI-052-0007'),
(8, 3, '2026-12-01 12:50:00', 0, 'Selesai', 'SiCepat BEST', 'RESI-052-0008'),
(1, 4, '2026-12-01 13:30:00', 8, 'Selesai', 'J&T Express', 'RESI-052-0009'),
(2, 1, '2026-12-01 14:10:00', 0, 'Selesai', 'JNE Reguler', 'RESI-052-0010'),
(3, 3, '2026-12-01 14:55:00', 8, 'Selesai', 'Anteraja', 'RESI-052-0011'),
(4, 4, '2026-12-01 15:40:00', 0, 'Selesai', 'J&T Express', 'RESI-052-0012'),
(5, 1, '2026-12-01 16:20:00', 8, 'Selesai', 'SiCepat BEST', 'RESI-052-0013'),
(6, 3, '2026-12-01 17:05:00', 0, 'Batal', 'JNE Reguler', NULL),
(7, 4, '2026-12-01 18:15:00', 8, 'Selesai', 'J&T Express', 'RESI-052-0014'),
(8, 1, '2026-12-01 19:30:00', 0, 'Selesai', 'Pos Kilat', 'RESI-052-0015'),

-- Tanggal 2: 2026-12-03 (ID 17 - 32)
(1, 3, '2026-12-03 08:25:00', 0, 'Selesai', 'J&T Express', 'RESI-052-0016'),
(2, 4, '2026-12-03 09:10:00', 8, 'Selesai', 'JNE Reguler', 'RESI-052-0017'),
(3, 1, '2026-12-03 09:50:00', 0, 'Selesai', 'SiCepat BEST', 'RESI-052-0018'),
(4, 3, '2026-12-03 10:35:00', 8, 'Selesai', 'Anteraja', 'RESI-052-0019'),
(5, 4, '2026-12-03 11:20:00', 0, 'Selesai', 'J&T Express', 'RESI-052-0020'),
(6, 1, '2026-12-03 12:05:00', 8, 'Selesai', 'JNE Reguler', 'RESI-052-0021'),
(7, 3, '2026-12-03 12:45:00', 0, 'Selesai', 'SiCepat BEST', 'RESI-052-0022'),
(8, 4, '2026-12-03 13:25:00', 8, 'Selesai', 'Pos Kilat', 'RESI-052-0023'),
(1, 1, '2026-12-03 14:15:00', 0, 'Selesai', 'JNE Reguler', 'RESI-052-0024'),
(2, 3, '2026-12-03 15:00:00', 8, 'Selesai', 'J&T Express', 'RESI-052-0025'),
(3, 4, '2026-12-03 15:45:00', 0, 'Batal', 'Anteraja', NULL),
(4, 1, '2026-12-03 16:30:00', 8, 'Selesai', 'SiCepat BEST', 'RESI-052-0026'),
(5, 3, '2026-12-03 17:15:00', 0, 'Selesai', 'J&T Express', 'RESI-052-0027'),
(6, 4, '2026-12-03 18:00:00', 8, 'Selesai', 'JNE Reguler', 'RESI-052-0028'),
(7, 1, '2026-12-03 18:50:00', 0, 'Selesai', 'Pos Kilat', 'RESI-052-0029'),
(8, 3, '2026-12-03 19:40:00', 8, 'Selesai', 'J&T Express', 'RESI-052-0030'),

-- Tanggal 3: 2026-12-05 (ID 33 - 48)
(1, 4, '2026-12-05 08:15:00', 8, 'Selesai', 'SiCepat BEST', 'RESI-052-0031'),
(2, 1, '2026-12-05 09:00:00', 0, 'Selesai', 'J&T Express', 'RESI-052-0032'),
(3, 3, '2026-12-05 09:45:00', 8, 'Selesai', 'JNE Reguler', 'RESI-052-0033'),
(4, 4, '2026-12-05 10:30:00', 0, 'Selesai', 'Anteraja', 'RESI-052-0034'),
(5, 1, '2026-12-05 11:10:00', 8, 'Selesai', 'J&T Express', 'RESI-052-0035'),
(6, 3, '2026-12-05 11:55:00', 0, 'Selesai', 'SiCepat BEST', 'RESI-052-0036'),
(7, 4, '2026-12-05 12:40:00', 8, 'Selesai', 'JNE Reguler', 'RESI-052-0037'),
(8, 1, '2026-12-05 13:20:00', 0, 'Selesai', 'Pos Kilat', 'RESI-052-0038'),
(1, 3, '2026-12-05 14:05:00', 8, 'Dikirim', 'J&T Express', 'RESI-052-0039'),
(2, 4, '2026-12-05 14:50:00', 0, 'Dikirim', 'JNE Reguler', 'RESI-052-0040'),
(3, 1, '2026-12-05 15:35:00', 8, 'Dikirim', 'SiCepat BEST', 'RESI-052-0041'),
(4, 3, '2026-12-05 16:15:00', 0, 'Dikirim', 'Anteraja', 'RESI-052-0042'),
(5, 4, '2026-12-05 17:00:00', 8, 'Dikirim', 'J&T Express', 'RESI-052-0043'),
(6, 1, '2026-12-05 17:45:00', 0, 'Batal', 'JNE Reguler', NULL),
(7, 3, '2026-12-05 18:30:00', 8, 'Dikirim', 'SiCepat BEST', 'RESI-052-0044'),
(8, 4, '2026-12-05 19:20:00', 0, 'Dikirim', 'J&T Express', 'RESI-052-0045'),

-- Tanggal 4: 2026-12-08 (ID 49 - 64)
(1, 1, '2026-12-08 08:30:00', 0, 'Dikirim', 'JNE Reguler', 'RESI-052-0046'),
(2, 3, '2026-12-08 09:15:00', 8, 'Dikirim', 'J&T Express', 'RESI-052-0047'),
(3, 4, '2026-12-08 10:00:00', 0, 'Dikirim', 'SiCepat BEST', 'RESI-052-0048'),
(4, 1, '2026-12-08 10:45:00', 8, 'Dikirim', 'Anteraja', 'RESI-052-0049'),
(5, 3, '2026-12-08 11:30:00', 0, 'Dikirim', 'J&T Express', 'RESI-052-0050'),
(6, 4, '2026-12-08 12:15:00', 8, 'Dikirim', 'JNE Reguler', 'RESI-052-0051'),
(7, 1, '2026-12-08 13:00:00', 0, 'Dikirim', 'Pos Kilat', 'RESI-052-0052'),
(8, 3, '2026-12-08 13:45:00', 8, 'Dikirim', 'SiCepat BEST', 'RESI-052-0053'),
(1, 4, '2026-12-08 14:30:00', 0, 'Lunas', 'J&T Express', 'RESI-052-0054'),
(2, 1, '2026-12-08 15:15:00', 8, 'Lunas', 'JNE Reguler', 'RESI-052-0055'),
(3, 3, '2026-12-08 16:00:00', 0, 'Lunas', 'Anteraja', 'RESI-052-0056'),
(4, 4, '2026-12-08 16:45:00', 8, 'Lunas', 'SiCepat BEST', 'RESI-052-0057'),
(5, 1, '2026-12-08 17:30:00', 0, 'Lunas', 'J&T Express', 'RESI-052-0058'),
(6, 3, '2026-12-08 18:15:00', 8, 'Lunas', 'JNE Reguler', 'RESI-052-0059'),
(7, 4, '2026-12-08 19:00:00', 0, 'Batal', 'Pos Kilat', NULL),
(8, 1, '2026-12-08 19:45:00', 8, 'Lunas', 'J&T Express', 'RESI-052-0060'),

-- Tanggal 5: 2026-12-10 (ID 65 - 80)
(1, 3, '2026-12-10 08:20:00', 8, 'Lunas', 'SiCepat BEST', 'RESI-052-0061'),
(2, 4, '2026-12-10 09:05:00', 0, 'Lunas', 'J&T Express', 'RESI-052-0062'),
(3, 1, '2026-12-10 09:50:00', 8, 'Lunas', 'JNE Reguler', 'RESI-052-0063'),
(4, 3, '2026-12-10 10:35:00', 0, 'Lunas', 'Anteraja', 'RESI-052-0064'),
(5, 4, '2026-12-10 11:20:00', 8, 'Lunas', 'J&T Express', 'RESI-052-0065'),
(6, 1, '2026-12-10 12:05:00', 0, 'Lunas', 'SiCepat BEST', 'RESI-052-0066'),
(7, 3, '2026-12-10 12:50:00', 8, 'Lunas', 'JNE Reguler', 'RESI-052-0067'),
(8, 4, '2026-12-10 13:35:00', 0, 'Lunas', 'Pos Kilat', 'RESI-052-0068'),
(1, 1, '2026-12-10 14:20:00', 8, 'Menunggu Bayar', 'J&T Express', NULL),
(2, 3, '2026-12-10 15:05:00', 0, 'Menunggu Bayar', 'JNE Reguler', NULL),
(3, 4, '2026-12-10 15:50:00', 8, 'Menunggu Bayar', 'SiCepat BEST', NULL),
(4, 1, '2026-12-10 16:35:00', 0, 'Menunggu Bayar', 'Anteraja', NULL),
(5, 3, '2026-12-10 17:20:00', 8, 'Menunggu Bayar', 'J&T Express', NULL),
(6, 4, '2026-12-10 18:05:00', 0, 'Menunggu Bayar', 'JNE Reguler', NULL),
(7, 1, '2026-12-10 18:50:00', 8, 'Menunggu Bayar', 'SiCepat BEST', NULL),
(8, 3, '2026-12-10 19:35:00', 0, 'Menunggu Bayar', 'J&T Express', NULL);

-- 5. Tabel Detail Transaksi: detail_pesanan (100 baris mencakup seluruh 80 pesanan)
INSERT INTO detail_pesanan (id_pesanan, id_pakaian, qty_detail_pesanan, harga_satuan_detail_pesanan) VALUES
-- Pesanan 1 s.d. 20 (masing-masing 2 item = 40 baris)
(1, 1, 2, 75000.00), (1, 7, 1, 185000.00),
(2, 2, 1, 95000.00), (2, 3, 1, 165000.00),
(3, 5, 1, 275000.00), (3, 1, 3, 75000.00),
(4, 9, 2, 135000.00), (4, 10, 1, 195000.00),
(5, 6, 2, 210000.00), (5, 8, 1, 220000.00),
(6, 4, 2, 150000.00), (6, 7, 2, 185000.00),
(7, 1, 4, 75000.00), (7, 2, 2, 95000.00),
(8, 9, 1, 135000.00), (8, 4, 1, 150000.00),
(9, 3, 2, 165000.00), (9, 8, 1, 220000.00),
(10, 10, 2, 195000.00), (10, 9, 1, 135000.00),
(11, 5, 1, 275000.00), (11, 6, 1, 210000.00),
(12, 7, 3, 185000.00), (12, 1, 2, 75000.00),
(13, 2, 3, 95000.00), (13, 8, 2, 220000.00),
(14, 4, 1, 150000.00), (14, 3, 1, 165000.00),
(15, 6, 2, 210000.00), (15, 7, 1, 185000.00),
(16, 10, 1, 195000.00), (16, 1, 2, 75000.00),
(17, 3, 2, 165000.00), (17, 5, 1, 275000.00),
(18, 9, 3, 135000.00), (18, 10, 2, 195000.00),
(19, 8, 2, 220000.00), (19, 2, 2, 95000.00),
(20, 4, 3, 150000.00), (20, 7, 1, 185000.00),

-- Pesanan 21 s.d. 80 (masing-masing 1 item = 60 baris)
(21, 1, 5, 75000.00), (22, 9, 2, 135000.00), (23, 5, 1, 275000.00), (24, 10, 2, 195000.00),
(25, 2, 4, 95000.00), (26, 3, 2, 165000.00), (27, 4, 1, 150000.00), (28, 6, 2, 210000.00),
(29, 7, 3, 185000.00), (30, 8, 2, 220000.00), (31, 1, 6, 75000.00), (32, 9, 3, 135000.00),
(33, 5, 2, 275000.00), (34, 10, 1, 195000.00), (35, 3, 3, 165000.00), (36, 4, 2, 150000.00),
(37, 6, 1, 210000.00), (38, 7, 2, 185000.00), (39, 8, 3, 220000.00), (40, 2, 5, 95000.00),
(41, 1, 8, 75000.00), (42, 9, 2, 135000.00), (43, 5, 1, 275000.00), (44, 10, 3, 195000.00),
(45, 3, 2, 165000.00), (46, 4, 1, 150000.00), (47, 6, 2, 210000.00), (48, 7, 4, 185000.00),
(49, 8, 2, 220000.00), (50, 2, 3, 95000.00), (51, 1, 4, 75000.00), (52, 9, 2, 135000.00),
(53, 5, 2, 275000.00), (54, 10, 2, 195000.00), (55, 3, 1, 165000.00), (56, 4, 3, 150000.00),
(57, 6, 2, 210000.00), (58, 7, 2, 185000.00), (59, 8, 1, 220000.00), (60, 2, 4, 95000.00),
(61, 1, 7, 75000.00), (62, 9, 1, 135000.00), (63, 5, 1, 275000.00), (64, 10, 2, 195000.00),
(65, 3, 3, 165000.00), (66, 4, 2, 150000.00), (67, 6, 3, 210000.00), (68, 7, 2, 185000.00),
(69, 8, 2, 220000.00), (70, 2, 2, 95000.00), (71, 1, 3, 75000.00), (72, 9, 4, 135000.00),
(73, 5, 1, 275000.00), (74, 10, 1, 195000.00), (75, 3, 2, 165000.00), (76, 4, 2, 150000.00),
(77, 6, 1, 210000.00), (78, 7, 3, 185000.00), (79, 8, 1, 220000.00), (80, 2, 2, 95000.00);

-- 6. Verifikasi Jumlah Baris & Sebaran Tanggal Transaksi
SELECT 'pelanggan' AS tabel, COUNT(*) AS jumlah_baris FROM pelanggan
UNION ALL
SELECT 'petugas', COUNT(*) FROM petugas
UNION ALL
SELECT 'pakaian', COUNT(*) FROM pakaian
UNION ALL
SELECT 'pesanan', COUNT(*) FROM pesanan
UNION ALL
SELECT 'detail_pesanan', COUNT(*) FROM detail_pesanan;

SELECT DATE(tanggal_pesanan) AS tanggal_transaksi, COUNT(*) AS jumlah_pesanan
FROM pesanan
GROUP BY DATE(tanggal_pesanan)
ORDER BY tanggal_transaksi;