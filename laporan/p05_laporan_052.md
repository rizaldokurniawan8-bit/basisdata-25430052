# Laporan Praktikum Basis Data - Pertemuan 05
**Nama:** Rizaldo Kurniawan  **NIM:** 25430052  **Kelas:** B  **Tanggal:** 8 Desember 2026

## 1. Tujuan Praktikum
1. Menerjemahkan skema relasional ternormalisasi (3NF) ke dalam skrip SQL *Data Definition Language* (`CREATE TABLE`, `DROP TABLE IF EXISTS`) menggunakan *storage engine* `InnoDB` dan *charset* `utf8mb4`.
2. Menerapkan batasan integritas data (`PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `DEFAULT`, dan `CHECK`) sesuai aturan bisnis serta parameter personal $P = (52 \bmod 9) + 1 = 8$.
3. Memverifikasi penegakan *constraint* melalui pengujian data negatif (*negative testing*) dan meninjau diagram relasi fisik pada phpMyAdmin Designer.

## 2. Ringkasan Dasar Teori
*Data Definition Language* (DDL) merupakan kelompok perintah SQL untuk mendefinisikan, mengubah, dan menghapus struktur objek basis data seperti database, tabel, dan indeks. Pada MariaDB, penggunaan *storage engine* `InnoDB` wajib diterapkan agar tabel mendukung transaksi ACID serta penegakan integritas referensial antar-tabel (`FOREIGN KEY`).

Untuk menjaga kualitas dan keakuratan data di tingkat skema, DDL menyediakan enam jenis *constraint* utama:
- **`PRIMARY KEY` & `UNIQUE`:** Menjamin ketunggalan identitas setiap baris (*entity integrity*) serta mencegah duplikasi nilai pada atribut kandidat kunci (seperti NIM atau nomor HP).
- **`NOT NULL` & `DEFAULT`:** Memastikan atribut wajib tidak dibiarkan kosong dan menyediakan nilai bawaan otomatis jika tidak diisi saat penyisipan data.
- **`CHECK`:** Membatasi domain nilai kolom berdasarkan ekspresi logika tertentu dalam satu baris.
- **`FOREIGN KEY`:** Menjaga keterhubungan antara tabel anak (*child*) dan tabel induk (*parent*) disertai aturan aksi referensial (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`, atau `ON DELETE CASCADE`).

## 3. Hasil Langkah Percobaan
Eksekusi skrip `p05_ddl_kopma_052.sql` dilakukan melalui XAMPP Shell menggunakan akun praktik `mhs_052` pada database `kopma_052`. Urutan `DROP TABLE IF EXISTS` disusun dari tabel anak ke tabel induk agar skrip bersifat idempoten saat dijalankan ulang.

![Eksekusi DDL Kopma dan Daftar Tabel](img/p05_ddl_kopma1_052.png)
*Gambar 3.1 Hasil eksekusi `p05_ddl_kopma_052.sql` melalui `SOURCE` dan verifikasi 5 tabel yang terbentuk di `kopma_052`.*

![Deskripsi Kolom Tabel Transaksi Kopma](img/p05_ddl_kopma2_052.png)
*Gambar 3.2 Struktur kolom dan atribut kunci pada tabel `penjualan` dan `detail_penjualan`.*

![Show Create Table Penjualan Kopma](img/p05_ddl_kopma3_052.png)
*Gambar 3.3 Verifikasi definisi `FOREIGN KEY` (`fk_penjualan_anggota` dan `fk_penjualan_petugas`) melalui `SHOW CREATE TABLE penjualan`.*

![Show Create Table Detail Penjualan Kopma](img/p05_ddl_kopma4_052.png)
*Gambar 3.4 Verifikasi `FOREIGN KEY` dan `CHECK` (`ck_detail_penjualan_qty` dan `ck_detail_penjualan_harga`) pada `detail_penjualan`.*

Selanjutnya dilakukan penyisipan 1 set data sampel valid dan 3 skenario pengujian negatif (*negative testing*) untuk membuktikan bahwa MariaDB menolak pelanggaran *constraint*:

![Pengujian Penolakan Constraint Kopma](img/p05_uji_kopma_052.png)
*Gambar 3.5 Hasil pengujian penolakan `UNIQUE` (`ERROR 1062`), `CHECK` (`ERROR 4025`), dan `FOREIGN KEY` (`ERROR 1452`) pada `kopma_052`.*

![Diagram Fisik Designer Kopma](img/p05_designer_kopma_052.png)
*Gambar 3.6 Visualisasi relasi fisik antar-tabel `kopma_052` pada menu Designer phpMyAdmin.*

## 4. Jawaban Titik Analisis
1. **Mengapa urutan `DROP TABLE IF EXISTS` harus dimulai dari tabel anak (`detail_penjualan`) sebelum tabel induk (`anggota`, `petugas`, `barang`)?**  
   Karena tabel anak memiliki *foreign key* yang mereferensikan *primary key* tabel induk. Jika tabel induk dihapus lebih dahulu, MariaDB akan menolak operasi tersebut (`ERROR 1451: Cannot delete or update a parent row`) demi menjaga integritas referensial.
2. **Mengapa aturan referensi pada `detail_penjualan` menggunakan `ON DELETE CASCADE`, sedangkan pada `penjualan` menggunakan `ON DELETE RESTRICT`?**  
   Baris rincian item (`detail_penjualan`) merupakan entitas lemah yang bergantung penuh pada header transaksi (`penjualan`); jika header transaksi dibatalkan/dihapus, rincian itemnya harus ikut terhapus otomatis. Sebaliknya, `anggota` dan `petugas` tidak boleh dihapus selama masih memiliki riwayat transaksi di tabel `penjualan` agar jejak audit keuangan tidak hilang.
3. **Mengapa pembatasan maksimal $P + 2 = 10$ jenis barang dalam satu transaksi belum dapat diterapkan dengan `CHECK`?**  
   Klausa `CHECK` pada MariaDB hanya mengevaluasi nilai kolom dalam satu baris tunggal saat `INSERT` atau `UPDATE`, sehingga tidak dapat menghitung jumlah baris (`COUNT(*)`) lintas baris untuk nomor transaksi yang sama. Batasan jumlah baris per transaksi akan ditangani pada level transaksi/prosedur di pertemuan berikutnya.

## 5. Hasil Latihan dan Modifikasi
Pada studi kasus `kopma_052`, dilakukan penamaan eksplisit pada seluruh *constraint* menggunakan konvensi `pk_`, `fk_`, `uq_`, dan `ck_` agar pesan galat mudah dilacak saat pengujian, serta penyesuaian aturan bisnis berbasis parameter $P = 8$:
- Menambahkan `CONSTRAINT uq_anggota_nim UNIQUE (nim_anggota)` pada tabel `anggota` sehingga pendaftaran NIM ganda langsung ditolak dengan kode `ERROR 1062`.
- Menambahkan `CONSTRAINT ck_barang_stok CHECK (stok_barang >= 0)` pada tabel `barang` untuk mencegah stok bernilai negatif (`ERROR 4025` saat diuji dengan nilai `-5`).
- Membatasi kuantitas pembelian per item pada `detail_penjualan` melalui `CHECK (qty_detail_pesanan BETWEEN 1 AND 10)` sesuai batas $P + 2 = 10$.

## 6. Tugas Mandiri: Milestone Proyek 05
Pada proyek mandiri **Toko Daring Pakaian (`toko_052`)**, skema relasional hasil normalisasi 3NF diimplementasikan dalam skrip `p05_ddl_toko_052.sql` dan dieksekusi menggunakan akun khusus proyek `dev_052`.

### Pemetaan Aturan Bisnis ($P = 8$) ke Constraint SQL
| Kode Aturan | Deskripsi Aturan Bisnis | Implementasi Constraint SQL |
| :--- | :--- | :--- |
| **AB-01** | Nomor HP pelanggan tidak boleh ganda | `CONSTRAINT uq_pelanggan_no_hp UNIQUE (no_hp_pelanggan)` |
| **AB-02** | Batas kuantitas maksimal per item adalah $P + 2 = 10$ unit | `CONSTRAINT ck_detail_pesanan_qty CHECK (qty_detail_pesanan BETWEEN 1 AND 10)` |
| **AB-03** | Persentase diskon pesanan mengikuti parameter $P = 8\%$ atau $0\%$ | `CONSTRAINT ck_pesanan_diskon CHECK (diskon_pesanan IN (0, 8))` |
| **AB-04** | Harga pakaian dan harga satuan pesanan harus bernilai positif | `ck_pakaian_harga CHECK (harga_pakaian > 0)` & `ck_detail_pesanan_harga CHECK (harga_satuan_detail_pesanan > 0)` |
| **AB-05** | Stok pakaian tidak boleh bernilai negatif | `CONSTRAINT ck_pakaian_stok CHECK (stok_pakaian >= 0)` |
| **AB-06** | Nomor resi pengiriman bersifat unik jika sudah diterbitkan | `CONSTRAINT uq_pesanan_no_resi UNIQUE (no_resi_pesanan)` |
| **AB-07** | Setiap pesanan harus merujuk ke pelanggan dan petugas yang valid | `fk_pesanan_pelanggan` & `fk_pesanan_petugas` (`ON UPDATE CASCADE ON DELETE RESTRICT`) |

![Eksekusi DDL Toko Daring](img/p05_ddl_toko1_052.png)
*Gambar 6.1 Hasil eksekusi `p05_ddl_toko_052.sql` melalui `SOURCE` pada database `toko_052`.*

![Show Create Table Pesanan Toko Daring](img/p05_ddl_toko2_052.png)
*Gambar 6.2 Verifikasi `CHECK` diskon (`ck_pesanan_diskon`) dan `FOREIGN KEY` pada tabel `pesanan`.*

![Show Create Table Detail Pesanan Toko Daring](img/p05_ddl_toko3_052.png)
*Gambar 6.3 Verifikasi `CHECK` kuantitas maksimal 10 (`ck_detail_pesanan_qty`) dan relasi tabel `detail_pesanan`.*

![Pengujian Penolakan Constraint Toko Daring](img/p05_uji_toko_052.png)
*Gambar 6.4 Hasil pengujian negatif pada `toko_052`: penolakan duplikasi nomor HP (`ERROR 1062`), diskon $15\%$ (`ERROR 4025`), kuantitas $11$ (`ERROR 4025`), dan `id_pelanggan = 999` (`ERROR 1452`).*

![Diagram Fisik Designer Toko Daring](img/p05_designer_toko_052.png)
*Gambar 6.5 Diagram relasi fisik 5 tabel proyek `toko_052` pada Designer phpMyAdmin.*

## 7. Pembahasan dan Kendala
Saat menjalankan perintah `SOURCE` pertama kali menggunakan akun `mhs_052`, muncul kendala teknis berupa **`ERROR 1044: Access denied for user 'mhs_052'@'localhost' to database 'kopma_052'`**. Ketika dicoba memberikan ulang hak akses lewat akun `root`, MariaDB memunculkan galat **`ERROR 1030: Got error 176 "Read page with wrong checksum" from storage engine Aria`** pada tabel sistem `mysql.db` dan `mysql.global_priv` akibat indeks tabel sistem Aria yang rusak (*corrupt*).

**Penyelesaian:**  
Layanan MySQL dihentikan sementara melalui XAMPP Control Panel, kemudian file log Aria yang rusak (`aria_log*`) dibersihkan dan tabel sistem bawaan dipulihkan dari direktori `d:\xampp\mysql\backup\mysql\` tanpa menyentuh berkas data proyek. Setelah MySQL dijalankan kembali, kedua database (`kopma_052` dan `toko_052`) serta akun `mhs_052`, `tamu_052`, dan `dev_052` didaftarkan ulang beserta hak aksesnya (`GRANT` dan `FLUSH PRIVILEGES`), sehingga seluruh skrip DDL dan pengujian *constraint* berjalan lancar tanpa galat.

## 8. Kesimpulan
1. Seluruh skema relasional untuk studi kasus koperasi (`kopma_052`) dan proyek mandiri toko daring pakaian (`toko_052`) berhasil diimplementasikan ke dalam skrip SQL DDL menggunakan *storage engine* `InnoDB`.
2. Seluruh aturan integritas data dan aturan bisnis berbasis parameter personal $P = 8$ (diskon $0\%$ atau $8\%$ serta batas kuantitas maksimal $P + 2 = 10$) berhasil ditegakkan dan terverifikasi melalui pengujian penolakan data negatif (`ERROR 1062`, `ERROR 4025`, dan `ERROR 1452`).

## 9. Pernyataan Penggunaan AI
Dalam penyusunan tugas Pertemuan 5 ini, AI (Gemini) digunakan sebagai asisten konsultasi teknis untuk memverifikasi sintaks SQL DDL dan penamaan *constraint*, membantu mendiagnosis pemulihan kerusakan tabel sistem *storage engine* Aria pada MariaDB XAMPP, serta menyusun kerangka format Markdown laporan. Seluruh eksekusi perintah SQL, pengujian skenario negatif, pengambilan tangkapan layar, pengaturan diagram phpMyAdmin Designer, dan pengunggahan ke GitHub dilakukan secara mandiri oleh penulis.

## 10. Bukti Git
- **Tautan Repositori:** `https://github.com/[username-github-anda]/basisdata-052`
- **Hash Commit:** `[Isi hash commit setelah git commit]`

## Checklist
*(Sesuaikan centang dengan butir checklist pada halaman akhir Pertemuan 5 di Buku Praktikum Basis Data)*
- [x] Skrip `p05_ddl_kopma_052.sql` tersedia di akar repositori dan dapat dijalankan ulang tanpa galat.
- [x] Skrip `p05_ddl_toko_052.sql` tersedia di akar repositori dengan penerapan aturan bisnis parameter personal $P = 8$.
- [x] Pengujian penolakan *constraint* (`UNIQUE`, `CHECK`, dan `FOREIGN KEY`) berhasil dilakukan pada `kopma_052` dan `toko_052`.
- [x] Tangkapan layar hasil eksekusi terminal dan diagram Designer phpMyAdmin tersimpan lengkap di folder `laporan/img/`.
- [x] Laporan `laporan/p05_laporan_052.md` disusun sesuai urutan struktur baku dan di-push ke repositori GitHub.