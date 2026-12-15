# Pengujian DML & Analisis Kasus Studi Koperasi (`kopma_052`)
**Nama:** Rizaldo Kurniawan | **NIM:** 25430052

## A. Tabel Skenario Uji DML & Integritas (`kopma_052`)

| Kode | Kategori | Rujukan Constraint / Aturan | Kueri SQL Masukan | Hasil Diharapkan | Hasil Nyata MariaDB | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **UK-01** | Positif | `pk_anggota`, `uq_anggota_nim` | `INSERT INTO anggota (nim_anggota, nama_anggota, prodi_anggota) VALUES ('25430099', 'Raka Pratama', 'Ilmu Komputer');` | 1 baris ditambahkan | `Query OK, 1 row affected` | **LULUS** |
| **UK-02** | Positif | `INSERT ... SELECT` harga historis | `INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan) SELECT 2, id_barang, 2, harga_barang FROM barang WHERE id_barang = 2;` | Harga tersalin otomatis (`3500.00`) | `Query OK, 1 row affected` | **LULUS** |
| **UK-03** | Positif | `sql_safe_updates = 1` dengan PK | `UPDATE barang SET stok_barang = stok_barang - 2 WHERE id_barang = 2;` | Stok berkurang 2 unit | `Query OK, 1 row affected` | **LULUS** |
| **UK-04** | Negatif | `sql_safe_updates = 1` tanpa kunci | `UPDATE barang SET harga_barang = 5000;` | Ditolak mode aman (`ERROR 1175`) | `ERROR 1175 (HY000): You are using safe update mode...` | **LULUS** |
| **UK-05** | Negatif | `uq_anggota_nim` | `INSERT INTO anggota (nim_anggota, nama_anggota, prodi_anggota) VALUES ('25430052', 'Duplikat NIM', 'Manajemen');` | Ditolak duplikat NIM (`ERROR 1062`) | `ERROR 1062 (23000): Duplicate entry '25430052' for key 'uq_anggota_nim'` | **LULUS** |
| **UK-06** | Negatif | `ck_detail_penjualan_qty` (`1..10`) | `INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan) VALUES (1, 1, 15, 6500.00);` | Ditolak batas kuantitas (`ERROR 4025`) | `ERROR 4025 (23000): CONSTRAINT ck_detail_penjualan_qty failed` | **LULUS** |
| **UK-07** | Negatif | `fk_penjualan_petugas` (`RESTRICT`) | `DELETE FROM petugas WHERE id_petugas = 1;` | Ditolak karena petugas punya transaksi (`ERROR 1451`) | `ERROR 1451 (23000): Cannot delete or update a parent row...` | **LULUS** |
| **UK-08** | Gagal (Utang Desain) | Validasi stok lintas tabel | `INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan) VALUES (3, 6, 10, 52000.00);` *(jika stok sisa < 10)* | Seharusnya ditolak jika `qty > stok_barang` | Baris tetap masuk (`Query OK`) karena `CHECK` hanya mengecek kolom internal tabel | **GAGAL** |

*(Catatan: Setelah menjalankan uji positif **UK-01** s.d. **UK-03**, jalankan kembali `p06_data_kopma_052.sql` agar status tabel kembali bersih sesuai keadaan awal).*

## B. Jawaban Titik Analisis & Latihan Modifikasi

1. **Titik Analisis 1 (`INSERT ... SELECT` vs Input Manual):**
   Mengambil `harga_barang` menggunakan `SELECT` mencegah kesalahan ketik (*human error*) harga saat transaksi. Ketika `harga_barang` di tabel `barang` naik 5% pada minggu berikutnya, catatan transaksi lama di `detail_penjualan` **tidak ikut berubah** karena kolom `harga_satuan_detail_penjualan` menyimpan salinan nilai historis saat nota dibuat.
2. **Titik Analisis 2 (`ON DELETE CASCADE` vs `ON DELETE RESTRICT`):**
   Menghapus baris di `penjualan` otomatis menghapus rinciannya di `detail_penjualan` karena *foreign key* `fk_detail_penjualan_penjualan` menggunakan `ON DELETE CASCADE`. Sebaliknya, menghapus `petugas` yang sudah melayani transaksi ditolak (`ERROR 1451`) karena `fk_penjualan_petugas` menggunakan `ON DELETE RESTRICT` demi menjaga jejak audit.
3. **Titik Analisis 3 (Uji Gagal / Utang Desain):**
   Skenario **UK-08** berstatus **GAGAL** karena *constraint* `ck_barang_stok CHECK (stok_barang >= 0)` hanya memeriksa nilai pada tabel `barang` saat baris di tabel tersebut diubah, dan tidak otomatis memblokir `INSERT` pada tabel `detail_penjualan` apabila `qty_detail_penjualan > stok_barang`. Mekanisme ini akan diselesaikan menggunakan blok transaksi (`START TRANSACTION`) dan pengecekan `ROW_COUNT()` pada Modul 14.
4. **Latihan Modifikasi (Kenaikan Harga 5% dengan `sql_safe_updates = 1`):**
   ```sql
   UPDATE barang
   SET harga_barang = ROUND(harga_barang * 1.05, -2)
   WHERE id_barang > 0 AND harga_barang < 10000;