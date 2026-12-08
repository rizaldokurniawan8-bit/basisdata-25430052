-- ==========================================================
-- Pertemuan 5: DDL & Constraint Proyek Toko Daring Pakaian
-- Nama : Rizaldo Kurniawan | NIM : 25430052 (P = 8)
-- ==========================================================

USE toko_052;
DROP TABLE IF EXISTS detail_pesanan;
DROP TABLE IF EXISTS pesanan;
DROP TABLE IF EXISTS pakaian;
DROP TABLE IF EXISTS petugas;
DROP TABLE IF EXISTS pelanggan;

-- 1. Tabel Induk: pelanggan
CREATE TABLE pelanggan (
    id_pelanggan INT AUTO_INCREMENT,
    nama_pelanggan VARCHAR(100) NOT NULL,
    no_hp_pelanggan VARCHAR(15) NOT NULL,
    alamat_pelanggan TEXT NOT NULL,
    CONSTRAINT pk_pelanggan PRIMARY KEY (id_pelanggan),
    CONSTRAINT uq_pelanggan_no_hp UNIQUE (no_hp_pelanggan)
) ENGINE=InnoDB;

-- 2. Tabel Induk: petugas
CREATE TABLE petugas (
    id_petugas INT AUTO_INCREMENT,
    nama_petugas VARCHAR(100) NOT NULL,
    jabatan_petugas VARCHAR(50) NOT NULL,
    CONSTRAINT pk_petugas PRIMARY KEY (id_petugas)
) ENGINE=InnoDB;

-- 3. Tabel Induk: pakaian
CREATE TABLE pakaian (
    id_pakaian INT AUTO_INCREMENT,
    nama_pakaian VARCHAR(100) NOT NULL,
    kategori_pakaian VARCHAR(50) NOT NULL,
    ukuran_pakaian ENUM('S', 'M', 'L', 'XL') NOT NULL,
    harga_pakaian DECIMAL(12,2) NOT NULL,
    stok_pakaian INT NOT NULL DEFAULT 0,
    CONSTRAINT pk_pakaian PRIMARY KEY (id_pakaian),
    CONSTRAINT ck_pakaian_harga CHECK (harga_pakaian > 0),
    CONSTRAINT ck_pakaian_stok CHECK (stok_pakaian >= 0)
) ENGINE=InnoDB;

-- 4. Tabel Transaksi: pesanan (AB-01, AB-03 diskon 8%, AB-06, AB-08)
CREATE TABLE pesanan (
    id_pesanan INT AUTO_INCREMENT,
    id_pelanggan INT NOT NULL,
    id_petugas INT NOT NULL,
    tanggal_pesanan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    diskon_pesanan TINYINT NOT NULL DEFAULT 0,
    status_pesanan ENUM('Menunggu Bayar', 'Lunas', 'Dikirim', 'Selesai', 'Batal') NOT NULL DEFAULT 'Menunggu Bayar',
    jasa_kirim_pesanan VARCHAR(50) NOT NULL,
    no_resi_pesanan VARCHAR(50) NULL,
    CONSTRAINT pk_pesanan PRIMARY KEY (id_pesanan),
    CONSTRAINT fk_pesanan_pelanggan FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan(id_pelanggan) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pesanan_petugas FOREIGN KEY (id_petugas)
        REFERENCES petugas(id_petugas) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_pesanan_diskon CHECK (diskon_pesanan IN (0, 8)),
    CONSTRAINT uq_pesanan_no_resi UNIQUE (no_resi_pesanan)
) ENGINE=InnoDB;

-- 5. Tabel Detail: detail_pesanan (AB-02 maksimal P + 2 = 10 item)
CREATE TABLE detail_pesanan (
    id_detail_pesanan INT AUTO_INCREMENT,
    id_pesanan INT NOT NULL,
    id_pakaian INT NOT NULL,
    qty_detail_pesanan INT NOT NULL,
    harga_satuan_detail_pesanan DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_detail_pesanan PRIMARY KEY (id_detail_pesanan),
    CONSTRAINT fk_detail_pesanan_pesanan FOREIGN KEY (id_pesanan)
        REFERENCES pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_pesanan_pakaian FOREIGN KEY (id_pakaian)
        REFERENCES pakaian(id_pakaian) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_detail_pesanan_qty CHECK (qty_detail_pesanan BETWEEN 1 AND 10),
    CONSTRAINT ck_detail_pesanan_harga CHECK (harga_satuan_detail_pesanan > 0)
) ENGINE=InnoDB;

-- Verifikasi struktur tabel & constraint
SHOW TABLES;
SHOW CREATE TABLE pesanan;
SHOW CREATE TABLE detail_pesanan;