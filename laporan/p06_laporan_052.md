# Laporan Praktikum Basis Data - Pertemuan 06
**Nama:** Rizaldo Kurniawan  **NIM:** 25430052  **Kelas:** B  **Tanggal:** 12 Desember 2026

## 1. Tujuan Praktikum
1. Mengisi data induk dan transaksi secara berurutan sesuai hierarki *foreign key* pada basis data `kopma_052` dan `toko_052`.
2. Menerapkan mode pembaruan aman (`SET SESSION sql_safe_updates = 1`) serta menyalin harga satuan historis menggunakan perintah `INSERT INTO ... SELECT`.
3. Memverifikasi keandalan *constraint* DDL (`PRIMARY KEY`, `UNIQUE`, `CHECK`, dan `FOREIGN KEY`) melalui skenario uji positif, uji negatif, serta mengidentifikasi batas kemampuan DDL (utang desain) untuk diselesaikan pada Pertemuan 14.

## 2. Ringkasan Dasar Teori
*Data Manipulation Language* (DML) digunakan untuk mengelola isi baris data pada tabel melalui perintah `INSERT`, `UPDATE`, dan `DELETE`. Pada skema relasional dengan *foreign key*, pengisian data wajib dimulai dari tabel induk sebelum tabel anak agar integritas referensial tetap terjaga, sedangkan penghapusan dilakukan dari tabel anak terlebih dahulu kecuali pada relasi yang menggunakan `ON DELETE CASCADE`.

Pengaktifan `SET SESSION sql_safe_updates = 1;` melindungi basis data dari perubahan atau penghapusan massal tanpa sengaja dengan menolak perintah `UPDATE` dan `DELETE` yang tidak menyertakan kolom kunci (*key column*) pada klausa `WHERE` (`ERROR 1175`). Pengujian basis data dilakukan melalui dua pendekatan: **uji positif** untuk memastikan data valid diterima, dan **uji negatif** untuk memastikan pelanggaran aturan bisnis ditolak oleh server sesuai *constraint* yang didefinisikan.

## 3. Hasil Langkah Percobaan
Pada tahap percobaan studi kasus koperasi (`kopma_052`), seluruh data diisi dan diuji melalui skrip `p06_data_kopma_052.sql` serta `p06_uji_kopma_052.md` menggunakan akun praktikum `mhs_052`:
* Pengisian data berjalan idempoten dari tabel induk (`anggota`: 6 baris, `petugas`: 5 baris, `barang`: 6 baris) ke tabel transaksi (`penjualan`: 5 baris pada 3 tanggal berbeda, `detail_penjualan`: 6 baris).
* Harga barang disalin otomatis saat transaksi menggunakan `INSERT INTO detail_penjualan ... SELECT`, diikuti simulasi pengurangan stok dan penambahan poin loyalitas dengan menyertakan kolom *primary key* pada klausa `WHERE`.
* Pengujian negatif pada `kopma_052` berhasil memunculkan `ERROR 1175` (mode aman tanpa kunci), `ERROR 1062` (duplikat NIM), `ERROR 4025` (kuantitas di luar rentang `1..10`), dan `ERROR 1451` (penghapusan petugas yang memiliki riwayat transaksi).

![Data Kopma Bagian 1](img/p06_data_kopma1_052.png)
*Gambar 1. Eksekusi skrip DML `p06_data_kopma_052.sql` pada basis data `kopma_052`.*

![Data Kopma Bagian 2](img/p06_data_kopma2_052.png)
*Gambar 2. Verifikasi jumlah baris seluruh tabel pada basis data `kopma_052`.*

![Uji Kopma 052](img/p06_uji_kopma_052.png)
*Gambar 3. Hasil eksekusi skenario uji positif dan negatif pada `kopma_052`.*

## 4. Jawaban Titik Analisis
1. **Titik Analisis 1 (`INSERT ... SELECT` vs Input Manual Harga):**
   Mengambil `harga_barang` langsung melalui kueri `SELECT` mencegah kesalahan ketik (*human error*) harga yang sedang berlaku saat transaksi dicatat. Ketika `harga_barang` di tabel `barang` dinaikkan sebesar 5% pada minggu berikutnya, catatan transaksi lama di `detail_penjualan` **tidak ikut berubah** karena kolom `harga_satuan_detail_penjualan` menyimpan salinan nilai historis saat nota dibuat.
2. **Titik Analisis 2 (`ON DELETE CASCADE` vs Penolakan Hapus Induk):**
   Menghapus baris pada tabel `penjualan` otomatis menghapus rincian itemnya di `detail_penjualan` karena *foreign key* `fk_detail_penjualan_penjualan` didefinisikan dengan `ON DELETE CASCADE`. Sebaliknya, menghapus `petugas` yang pernah melayani transaksi ditolak server dengan `ERROR 1451` karena `fk_penjualan_petugas` menggunakan `ON DELETE RESTRICT` demi menjaga jejak audit transaksi. Apabila petugas berhenti bekerja, datanya tidak dihapus melainkan dinonaktifkan hak aksesnya.
3. **Titik Analisis 3 (Uji Gagal / Utang Desain):**
   Skenario uji **UK-08** berstatus **GAGAL** karena *constraint* `ck_barang_stok CHECK (stok_barang >= 0)` pada tabel `barang` hanya memeriksa nilai kolom internal tabel `barang` saat baris tersebut diubah, sehingga tidak otomatis memblokir `INSERT` pada tabel `detail_penjualan` apabila `qty_detail_penjualan` melebihi `stok_barang` yang tersedia. Validasi lintas tabel ini dicatat sebagai utang desain untuk diselesaikan menggunakan transaksi atomik (`START TRANSACTION`) pada Pertemuan 14.

## 5. Hasil Latihan dan Modifikasi
1. **Modifikasi Kenaikan Harga 5% dengan Pembulatan dan Mode Aman:**
   Perintah pembaruan harga barang menggunakan fungsi `ROUND(harga_jual * 1.05, -2)` dan menyertakan kolom kunci `id_barang > 0` pada klausa `WHERE` agar tetap lolos saat `SET SESSION sql_safe_updates = 1;` aktif:
   ```sql
   UPDATE barang
   SET harga_barang = ROUND(harga_barang * 1.05, -2)
   WHERE id_barang > 0 AND harga_barang < 10000;
   ```
2. **Arsip Anggota Nonaktif Tanpa Melanggar Referensi Transaksi:**
   Pemindahan data anggota nonaktif ke tabel arsip mensyaratkan pengecualian `id_anggota NOT IN (SELECT id_anggota FROM penjualan)` sebelum perintah `DELETE` dijalankan agar tidak ditolak oleh *constraint* `fk_penjualan_anggota` (`ON DELETE RESTRICT`).

## 6. Tugas Mandiri: Milestone Proyek 06
Pada proyek mandiri **Toko Daring Pakaian (`toko_052`)** dengan parameter personal $P = (52 \bmod 9) + 1 = 8$, seluruh artefak DML dan pengujian didokumentasikan pada `p06_data_052.sql` dan `p06_uji_052.md` menggunakan akun `dev_052`:
* **Kelengkapan Data:** Tabel induk terisi melebihi syarat minimum (`pelanggan`: 8 baris, `petugas`: 6 baris, `pakaian`: 10 baris). Tabel transaksi utama `pesanan` terisi tepat $10 \times P = \mathbf{80\text{ baris}}$ yang tersebar merata pada **5 tanggal berbeda** (`2026-12-01`, `2026-12-03`, `2026-12-05`, `2026-12-08`, dan `2026-12-10`), dilengkapi **100 baris** rincian pada `detail_pesanan`.
* **Kepatuhan Aturan Bisnis & Pengujian:** Seluruh data mematuhi `AB-01` s.d. `AB-08` (nomor HP unik, kuantitas `1..10`, diskon `0%` atau `8%`, serta nomor resi unik). Dari 12 skenario uji pada `p06_uji_052.md`, 5 uji positif dan 6 uji negatif berstatus **LULUS**, sedangkan 1 skenario (`UT-12`: pemesanan melebihi sisa stok pakaian) berstatus **GAGAL** sebagai utang desain lintas tabel menuju Pertemuan 14.

![Data Toko Bagian 1](img/p06_data_toko1_052.png)
*Gambar 4. Eksekusi skrip idempoten `p06_data_052.sql` pada basis data `toko_052`.*

![Data Toko Bagian 2](img/p06_data_toko2_052.png)
*Gambar 5. Verifikasi 80 transaksi pesanan pada 5 tanggal berbeda dan 100 detail pesanan di `toko_052`.*

![Uji Toko 052](img/p06_uji_toko_052.png)
*Gambar 6. Hasil pengujian negatif (`ERROR 1062`, `ERROR 4025`) dan simulasi utang desain `UT-12` pada `toko_052`.*

## 7. Pembahasan dan Kendala
* **Kendala Akses Akun & Checksum Tabel Sistem MariaDB:** Saat awal pengujian melalui XAMPP Shell, muncul `ERROR 1045 (Access denied)` dan `ERROR 1030 (Got error 176 "Read page with wrong checksum" from storage engine Aria)` ketika menjalankan `FLUSH PRIVILEGES`. Kendala diatasi dengan memperbaiki tabel sistem `mysql` (`REPAIR TABLE global_priv, db, tables_priv, columns_priv, procs_priv, proxies_priv;`) melalui akun `root`, lalu mendaftarkan ulang hak akses `mhs_052` dan `dev_052`.
* **Kesalahan Sintaks Komentar Markdown di Berkas SQL:** Sempat terjadi `ERROR 1064` pada baris awal `p06_data_052.sql` karena teks judul Markdown ikut tersalin ke dalam skrip SQL. Berkas dibersihkan sehingga hanya memuat komentar SQL (`--`) dan perintah SQL murni.
* **Keterbatasan Validasi Stok Lintas Tabel:** *Constraint* `CHECK` pada DDL bekerja per tabel secara terpisah sehingga belum dapat memblokir `INSERT` pada `detail_pesanan` ketika kuantitas melebihi `stok_pakaian` di tabel `pakaian`.

## 8. Kesimpulan
1. Pengisian data DML wajib mengikuti urutan dari tabel induk ke tabel anak agar selaras dengan *foreign key*, serta dirancang idempoten dengan mengosongkan tabel secara berurutan dari anak ke induk disertai reset `AUTO_INCREMENT`.
2. Pengaktifan `sql_safe_updates = 1` efektif mencegah modifikasi massal tanpa kolom kunci, sedangkan `INSERT INTO ... SELECT` menjaga konsistensi harga historis pada tabel detail transaksi.
3. Pengujian negatif membuktikan *constraint* `UNIQUE`, `CHECK`, dan `FOREIGN KEY` bekerja sesuai aturan bisnis `kopma_052` dan `toko_052`, sementara validasi stok lintas tabel dicatat sebagai utang desain untuk transaksi atomik pada Pertemuan 14.

## 9. Pernyataan Penggunaan AI
Dalam penyusunan tugas Pertemuan 6 ini, saya menggunakan bantuan asisten AI (Gemini) untuk membantu menyusun kerangka data sampel 80 transaksi `toko_052` agar sesuai dengan parameter $P = 8$ serta mendiagnosis pesan galat `ERROR 1030` (Aria checksum) dan `ERROR 1064` pada MariaDB. Seluruh skrip SQL, skenario uji positif/negatif, dan tangkapan layar dieksekusi serta diverifikasi secara mandiri pada lingkungan MariaDB lokal saya.

## 10. Bukti Git
* **Tautan Repositori:** `https://github.com/rizaldokurniawan8-bit/basisdata-25430052`
* **Hash Commit Pertemuan 6:** `<isi_hash_commit_setelah_commit_pertama>`

## Checklist
- [x] Berkas laporan disimpan di `laporan/p06_laporan_052.md` dengan urutan struktur baku yang lengkap.
- [x] Seluruh tangkapan layar tersimpan di folder `laporan/img/` dan tampil dengan benar pada laporan Markdown.
- [x] Berkas `p06_data_kopma_052.sql` dan `p06_uji_kopma_052.md` sudah dijalankan dan diverifikasi pada `kopma_052`.
- [x] Berkas `p06_data_052.sql` (minimal 5 baris induk, $10 \times P = 80$ transaksi pada minimal 3 tanggal) dan `p06_uji_052.md` (minimal 10 skenario uji termasuk 1 utang desain) sudah diverifikasi pada `toko_052`.
- [x] Seluruh berkas Pertemuan 6 sudah di-*commit* dan di-*push* ke repositori GitHub sebelum batas waktu.