# Pertemuan 4: Normalisasi dan Pemetaan Skema Relasional
**Nama:** Rizaldo Kurniawan | **NIM:** 25430052 | **Kelas:** B

---

## Bagian 1: Normalisasi Studi Kasus Koperasi (`kopma_052`)

### 1.1 Tahapan Normalisasi Dokumen Nota Penjualan Kopma
1. **UNF (Unnormalized Form):**
   Seluruh atribut dari satu struk transaksi penjualan dicatat dalam satu relasi, termasuk grup barang yang berulang (`{...}`):
   > `Nota_Kopma(id_penjualan, tanggal_penjualan, id_anggota, nim_anggota, nama_anggota, prodi_anggota, poin_loyalitas_anggota, id_petugas, nama_petugas, {id_barang, nama_barang, harga_barang, qty_detail, subtotal}, total_penjualan)`

2. **1NF (First Normal Form):**
   Menghilangkan *repeating group* sehingga setiap sel bernilai atomik dan menentukan kunci primer gabungan (*Composite PK*):
   > `Penjualan_1NF(`**`id_penjualan, id_barang`**`, tanggal_penjualan, id_anggota, nim_anggota, nama_anggota, prodi_anggota, poin_loyalitas_anggota, id_petugas, nama_petugas, nama_barang, harga_barang, qty_detail, subtotal, total_penjualan)`

3. **2NF (Second Normal Form):**
   Memisahkan atribut yang hanya bergantung pada sebagian kunci primer (*Partial Dependency*):
   * **barang**(`id_barang` [PK], `nama_barang`, `harga_barang`, `stok_barang`)
   * **penjualan**(`id_penjualan` [PK], `tanggal_penjualan`, `id_anggota`, `nim_anggota`, `nama_anggota`, `prodi_anggota`, `poin_loyalitas_anggota`, `id_petugas`, `nama_petugas`, `total_penjualan`)
   * **detail_penjualan**(`id_penjualan` [PK, FK], `id_barang` [PK, FK], `qty_detail`, `subtotal`)

4. **3NF (Third Normal Form):**
   Menghilangkan ketergantungan transitif (*Transitive Dependency*) serta menghapus kolom turunan hasil kalkulasi (`subtotal` dan `total_penjualan` dihapus karena dapat dihitung dari `qty * harga_satuan`):
   * **anggota**(`id_anggota` [PK], `nim_anggota` [UQ], `nama_anggota`, `prodi_anggota`, `poin_loyalitas_anggota`)
   * **petugas**(`id_petugas` [PK], `nama_petugas`, `jabatan_petugas`)
   * **barang**(`id_barang` [PK], `nama_barang`, `harga_barang`, `stok_barang`)
   * **penjualan**(`id_penjualan` [PK], `tanggal_penjualan`, `id_anggota` [FK], `id_petugas` [FK])
   * **detail_penjualan**(`id_detail_penjualan` [PK], `id_penjualan` [FK], `id_barang` [FK], `qty_detail_penjualan`, `harga_satuan_detail_penjualan`)

### 1.2 Validasi Silang dengan ERD P3 (`p03_erd_kopma_052.drawio`)
Hasil akhir 3NF di atas cocok dengan entitas yang sudah dirancang pada ERD P3 (beserta penambahan atribut `poin_loyalitas_anggota` pada hasil latihan P3). Dengan pemecahan ini, ketiga anomali data teratasi:
* **Anomali Insert:** Data barang baru atau anggota baru dapat dimasukkan tanpa harus menunggu ada transaksi penjualan terlebih dahulu.
* **Anomali Update:** Perubahan harga barang di tabel `barang` tidak merusak riwayat harga pada transaksi lama di `detail_penjualan`.
* **Anomali Delete:** Penghapusan satu baris transaksi tidak ikut menghapus data master anggota maupun barang.

---

## Bagian 2: Normalisasi & Skema Relasional Proyek Toko Daring (`toko_052`)

### 2.1 Tahapan Normalisasi Faktur Pesanan Toko Daring
Mengacu pada dokumen sumber **Faktur Pesanan Halaman Checkout** (P2 Bagian 8) dan hasil tinjauan klien (P3 Bagian 6E):

1. **UNF (Unnormalized Form):**
   > `Faktur_Toko(id_pesanan, tanggal_pesanan, diskon_pesanan, status_pesanan, jasa_kirim_pesanan, no_resi_pesanan, id_pelanggan, nama_pelanggan, no_hp_pelanggan, alamat_pelanggan, id_petugas, nama_petugas, {id_pakaian, nama_pakaian, kategori_pakaian, ukuran_pakaian, harga_pakaian, qty_detail, subtotal}, total_tagihan)`

2. **1NF (First Normal Form):**
   Menghilangkan grup berulang item pakaian sehingga setiap kolom bernilai atomik:
   > `Pesanan_1NF(`**`id_pesanan, id_pakaian`**`, tanggal_pesanan, diskon_pesanan, status_pesanan, jasa_kirim_pesanan, no_resi_pesanan, id_pelanggan, nama_pelanggan, no_hp_pelanggan, alamat_pelanggan, id_petugas, nama_petugas, nama_pakaian, kategori_pakaian, ukuran_pakaian, harga_pakaian, qty_detail, subtotal, total_tagihan)`

3. **2NF (Second Normal Form):**
   Memisahkan atribut yang hanya bergantung pada `id_pakaian` dan `id_pesanan`:
   * **pakaian**(`id_pakaian` [PK], `nama_pakaian`, `kategori_pakaian`, `ukuran_pakaian`, `harga_pakaian`, `stok_pakaian`)
   * **pesanan**(`id_pesanan` [PK], `tanggal_pesanan`, `diskon_pesanan`, `status_pesanan`, `jasa_kirim_pesanan`, `no_resi_pesanan`, `id_pelanggan`, `nama_pelanggan`, `no_hp_pelanggan`, `alamat_pelanggan`, `id_petugas`, `nama_petugas`, `total_tagihan`)
   * **detail_pesanan**(`id_pesanan` [PK, FK], `id_pakaian` [PK, FK], `qty_detail`, `subtotal`)

4. **3NF (Third Normal Form):**
   Memisahkan ketergantungan transitif (`nama_pelanggan`, `no_hp_pelanggan`, `alamat_pelanggan` bergantung pada `id_pelanggan`; `nama_petugas` bergantung pada `id_petugas`) serta menghilangkan atribut turunan `subtotal` dan `total_tagihan`:
   * **pelanggan**(`id_pelanggan` [PK], `nama_pelanggan`, `no_hp_pelanggan` [UQ], `alamat_pelanggan`)
   * **petugas**(`id_petugas` [PK], `nama_petugas`, `jabatan_petugas`)
   * **pakaian**(`id_pakaian` [PK], `nama_pakaian`, `kategori_pakaian`, `ukuran_pakaian`, `harga_pakaian`, `stok_pakaian`)
   * **pesanan**(`id_pesanan` [PK], `id_pelanggan` [FK], `id_petugas` [FK], `tanggal_pesanan`, `diskon_pesanan`, `status_pesanan`, `jasa_kirim_pesanan`, `no_resi_pesanan` [UQ])
   * **detail_pesanan**(`id_detail_pesanan` [PK], `id_pesanan` [FK], `id_pakaian` [FK], `qty_detail_pesanan`, `harga_satuan_detail_pesanan`)

*(Catatan Sinkronisasi P3: Kelima tabel hasil 3NF di atas tepat sama dengan 5 entitas pada `p03_erd_052.drawio`).*

### 2.2 Pemetaan Skema Relasional & Constraint (Persiapan DDL P5)
Parameter personal NIM `25430052` ($P = 8$): batas maksimal item per transaksi = $P + 2 = 10$ (`AB-02`) dan promo diskon = $P = 8\%$ (`AB-03`).

| Tabel | Nama Kolom | Tipe Data | Kunci & Aturan Constraint |
| :--- | :--- | :--- | :--- |
| **pelanggan** | `id_pelanggan` | `INT AUTO_INCREMENT` | `PRIMARY KEY` (`pk_pelanggan`) |
| | `nama_pelanggan` | `VARCHAR(100)` | `NOT NULL` |
| | `no_hp_pelanggan` | `VARCHAR(15)` | `NOT NULL`, `UNIQUE` (`uq_pelanggan_hp`) |
| | `alamat_pelanggan` | `TEXT` | `NOT NULL` |
| **petugas** | `id_petugas` | `INT AUTO_INCREMENT` | `PRIMARY KEY` (`pk_petugas`) |
| | `nama_petugas` | `VARCHAR(100)` | `NOT NULL` |
| | `jabatan_petugas` | `VARCHAR(50)` | `NOT NULL` (Admin Katalog / Gudang) |
| **pakaian** | `id_pakaian` | `INT AUTO_INCREMENT` | `PRIMARY KEY` (`pk_pakaian`) |
| | `nama_pakaian` | `VARCHAR(100)` | `NOT NULL` |
| | `kategori_pakaian` | `VARCHAR(50)` | `NOT NULL` |
| | `ukuran_pakaian` | `ENUM('S','M','L','XL')` | `NOT NULL` |
| | `harga_pakaian` | `DECIMAL(12,2)` | `NOT NULL`, `CHECK (harga_pakaian > 0)` |
| | `stok_pakaian` | `INT` | `NOT NULL`, `CHECK (stok_pakaian >= 0)` |
| **pesanan** | `id_pesanan` | `INT AUTO_INCREMENT` | `PRIMARY KEY` (`pk_pesanan`) |
| | `id_pelanggan` | `INT` | `NOT NULL`, `FOREIGN KEY` -> `pelanggan(id_pelanggan)` (`AB-01`) |
| | `id_petugas` | `INT` | `NOT NULL`, `FOREIGN KEY` -> `petugas(id_petugas)` |
| | `tanggal_pesanan` | `DATETIME` | `NOT NULL` |
| | `diskon_pesanan` | `TINYINT` | `DEFAULT 0`, `CHECK (diskon_pesanan IN (0, 8))` (`AB-03`) |
| | `status_pesanan` | `ENUM('Menunggu Bayar','Lunas','Dikirim','Selesai','Batal')` | `NOT NULL` (`AB-06`, `AB-08`) |
| | `jasa_kirim_pesanan` | `VARCHAR(50)` | `NOT NULL` |
| | `no_resi_pesanan` | `VARCHAR(50)` | `NULL`, `UNIQUE` (`uq_pesanan_resi`, `AB-08`) |
| **detail_pesanan** | `id_detail_pesanan` | `INT AUTO_INCREMENT` | `PRIMARY KEY` (`pk_detail_pesanan`) |
| | `id_pesanan` | `INT` | `NOT NULL`, `FOREIGN KEY` -> `pesanan(id_pesanan)` |
| | `id_pakaian` | `INT` | `NOT NULL`, `FOREIGN KEY` -> `pakaian(id_pakaian)` |
| | `qty_detail_pesanan` | `INT` | `NOT NULL`, `CHECK (qty_detail_pesanan BETWEEN 1 AND 10)` (`AB-02`) |
| | `harga_satuan_detail_pesanan` | `DECIMAL(12,2)` | `NOT NULL`, `CHECK (harga_satuan_detail_pesanan > 0)` |

### 2.3 Verifikasi Kebutuhan Informasi (KI) terhadap Skema 3NF
* **KI-01 (Stok menipis < 5):** Dijawab langsung dari tabel `pakaian` dengan filter `stok_pakaian < 5`.
* **KI-02 (Riwayat pesanan & status pengiriman pelanggan):** Dijawab melalui relasi `pelanggan` -> `pesanan` (kolom `status_pesanan`, `jasa_kirim_pesanan`, `no_resi_pesanan`).
* **KI-03 (Laporan omzet / pendapatan harian & bulanan):** Dijawab dengan menggabungkan `pesanan` (filter `status_pesanan = 'Lunas'`) dan `detail_pesanan` (`SUM(qty_detail_pesanan * harga_satuan_detail_pesanan)`).
* **KI-04 (Daftar 80 pesanan harian & pakaian terlaris):** Dijawab dari `pesanan` dikelompokkan per tanggal dan `pakaian` -> `detail_pesanan`.