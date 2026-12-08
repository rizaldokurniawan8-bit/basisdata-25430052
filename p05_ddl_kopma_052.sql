-- ==========================================================
-- Pertemuan 5: DDL & Constraint Studi Kasus Koperasi
-- Nama : Rizaldo Kurniawan | NIM : 25430052
-- ==========================================================

USE kopma_052;
DROP TABLE IF EXISTS detail_penjualan;
DROP TABLE IF EXISTS penjualan;
DROP TABLE IF EXISTS barang;
DROP TABLE IF EXISTS petugas;
DROP TABLE IF EXISTS anggota;

-- 1. Tabel Induk: anggota
CREATE TABLE anggota (
    id_anggota INT AUTO_INCREMENT,
    nim_anggota VARCHAR(15) NOT NULL,
    nama_anggota VARCHAR(100) NOT NULL,
    prodi_anggota VARCHAR(60) NOT NULL,
    poin_loyalitas_anggota INT NOT NULL DEFAULT 0,
    CONSTRAINT pk_anggota PRIMARY KEY (id_anggota),
    CONSTRAINT uq_anggota_nim UNIQUE (nim_anggota),
    CONSTRAINT ck_anggota_poin CHECK (poin_loyalitas_anggota >= 0)
) ENGINE=InnoDB;

-- 2. Tabel Induk: petugas
CREATE TABLE petugas (
    id_petugas INT AUTO_INCREMENT,
    nama_petugas VARCHAR(100) NOT NULL,
    jabatan_petugas VARCHAR(50) NOT NULL,
    CONSTRAINT pk_petugas PRIMARY KEY (id_petugas)
) ENGINE=InnoDB;

-- 3. Tabel Induk: barang
CREATE TABLE barang (
    id_barang INT AUTO_INCREMENT,
    nama_barang VARCHAR(100) NOT NULL,
    harga_barang DECIMAL(12,2) NOT NULL,
    stok_barang INT NOT NULL DEFAULT 0,
    CONSTRAINT pk_barang PRIMARY KEY (id_barang),
    CONSTRAINT ck_barang_harga CHECK (harga_barang > 0),
    CONSTRAINT ck_barang_stok CHECK (stok_barang >= 0)
) ENGINE=InnoDB;

-- 4. Tabel Transaksi: penjualan
CREATE TABLE penjualan (
    id_penjualan INT AUTO_INCREMENT,
    id_anggota INT NOT NULL,
    id_petugas INT NOT NULL,
    tanggal_penjualan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_penjualan PRIMARY KEY (id_penjualan),
    CONSTRAINT fk_penjualan_anggota FOREIGN KEY (id_anggota)
        REFERENCES anggota(id_anggota) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_penjualan_petugas FOREIGN KEY (id_petugas)
        REFERENCES petugas(id_petugas) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5. Tabel Detail: detail_penjualan
CREATE TABLE detail_penjualan (
    id_detail_penjualan INT AUTO_INCREMENT,
    id_penjualan INT NOT NULL,
    id_barang INT NOT NULL,
    qty_detail_penjualan INT NOT NULL,
    harga_satuan_detail_penjualan DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_detail_penjualan PRIMARY KEY (id_detail_penjualan),
    CONSTRAINT fk_detail_penjualan_penjualan FOREIGN KEY (id_penjualan)
        REFERENCES penjualan(id_penjualan) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_penjualan_barang FOREIGN KEY (id_barang)
        REFERENCES barang(id_barang) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_detail_penjualan_qty CHECK (qty_detail_penjualan BETWEEN 1 AND 10),
    CONSTRAINT ck_detail_penjualan_harga CHECK (harga_satuan_detail_penjualan > 0)
) ENGINE=InnoDB;

-- Verifikasi struktur tabel
SHOW TABLES;
DESCRIBE penjualan;
DESCRIBE detail_penjualan;

-- Verifikasi struktur tabel & constraint
SHOW TABLES;
SHOW CREATE TABLE penjualan;
SHOW CREATE TABLE detail_penjualan;