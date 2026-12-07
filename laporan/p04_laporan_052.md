# Laporan Praktikum Basis Data - Pertemuan 04
**Nama:** Rizaldo Kurniawan  **NIM:** 25430052  **Kelas:** B  **Tanggal:** 7 Desember 2026

## 1. Tujuan Praktikum
1. Memahami konsep ketergantungan fungsional (*functional dependency*) serta anomali *insert*, *update*, dan *delete*.
2. Melakukan proses normalisasi bertahap dari UNF, 1NF, 2NF, hingga 3NF pada studi kasus koperasi dan proyek mandiri.
3. Memvalidasi kesesuaian hasil normalisasi 3NF terhadap ERD Pertemuan 3 dan Kebutuhan Informasi (KI).
4. Menyusun skema relasional baku beserta rincian tipe data dan batasan (*constraint*) sebagai dasar skrip DDL Pertemuan 5.

## 2. Ringkasan Dasar Teori
Normalisasi adalah teknik perancangan basis data secara *bottom-up* untuk mengurangi redundansi data dan mencegah anomali *insert*, *update*, serta *delete*. Bentuk Normal Pertama (1NF) mewajibkan setiap atribut bernilai atomik tanpa grup berulang. Bentuk Normal Kedua (2NF) menghilangkan ketergantungan parsial terhadap sebagian kunci primer gabungan. Bentuk Normal Ketiga (3NF) menghilangkan ketergantungan transitif antar-atribut non-kunci serta atribut turunan hasil kalkulasi.

## 3. Hasil Langkah Percobaan
Proses normalisasi pada studi kasus Koperasi Mahasiswa Sejahtera (`kopma_052`) menghasilkan 5 tabel dalam bentuk 3NF (`anggota`, `petugas`, `barang`, `penjualan`, dan `detail_penjualan`) yang selaras dengan ERD Pertemuan 3.

![Normalisasi Kopma Bagian 1](img/p04_normalisasi_kopma_052.png)
*Keterangan: Tahapan pemecahan dokumen nota penjualan koperasi dari UNF hingga 3NF.*

![Normalisasi Kopma Bagian 2](img/p04_normalisasi_kopma2_052.png)
*Keterangan: Validasi silang hasil 3NF kopma_052 terhadap pencegahan anomali insert, update, dan delete.*

## 4. Jawaban Titik Analisis
* **Mengapa atribut `subtotal` dan `total_penjualan` dihapus pada 3NF?** Karena kedua nilai tersebut merupakan atribut turunan yang dapat dihitung langsung dari perkalian `qty_detail_penjualan * harga_satuan_detail_penjualan`. Menyimpannya secara fisik berisiko menimbulkan inkonsistensi data apabila jumlah item diubah tanpa memperbarui totalnya.
* **Mengapa `harga_satuan_detail_penjualan` tetap disimpan di tabel detail meskipun sudah ada `harga_barang` di tabel `barang`?** Karena harga barang dapat berubah sewaktu-waktu. Menyimpan harga saat transaksi terjadi menjaga akurasi historis nota lama agar tidak ikut berubah saat harga master diperbarui.

## 5. Hasil Latihan dan Modifikasi
* **Validasi Atribut Poin Loyalitas:** Atribut `poin_loyalitas_anggota` yang ditambahkan pada Pertemuan 3 tetap dipertahankan di tabel `anggota` karena bergantung penuh hanya pada kunci primer `id_anggota` (memenuhi 2NF dan 3NF).
* **Penyeragaman Nama Kolom:** Seluruh atribut pada hasil 3NF `kopma_052` disesuaikan agar memakai akhiran nama tabelnya (`nama_anggota`, `harga_barang`, `qty_detail_penjualan`) sebagai persiapan skrip SQL pada Pertemuan 5.

## 6. Tugas Mandiri: Milestone Proyek 04
Tema Proyek: Toko Daring Pakaian (`toko_052`)

Normalisasi dokumen Faktur Pesanan menghasilkan 5 tabel 3NF (`pelanggan`, `petugas`, `pakaian`, `pesanan`, `detail_pesanan`) yang selaras dengan ERD Pertemuan 3 dan aturan bisnis NIM `052` ($P = 8$, maksimal 10 item per pesanan, dan diskon 8%).

![Skema Relasional Toko Daring 1](img/p04_skema_toko_052.png)
![Skema Relasional Toko Daring 2](img/p04_skema_toko2_052.png)
![Skema Relasional Toko Daring 3](img/p04_skema_toko3_052.png)
![Skema Relasional Toko Daring 4](img/p04_skema_toko4_052.png)
![Skema Relasional Toko Daring 5](img/p04_skema_toko5_052.png)
*Keterangan: Tahapan normalisasi UNF–3NF, pemetaan tipe data, constraint (PK, FK, UNIQUE, CHECK), serta verifikasi Kebutuhan Informasi (KI) pada proyek toko_052 (rincian lengkap tersedia pada berkas `p04_normalisasi_052.md`).*

## 7. Pembahasan dan Kendala
Kendala utama adalah memastikan seluruh penamaan kolom mengikuti aturan akhiran nama tabel (`_<nama_tabel>`) serta menyelaraskan atribut tambahan dari tinjauan klien di Pertemuan 3 (`status_pesanan` dan `jasa_kirim_pesanan`) agar konsisten antara dokumen kebutuhan data, ERD, dan skema relasional.

## 8. Kesimpulan
Normalisasi hingga tahap 3NF terbukti mampu memverifikasi desain ERD yang dibuat sebelumnya. Pemetaan skema relasional beserta aturan `CHECK`, `UNIQUE`, dan `FOREIGN KEY` mempermudah tahap implementasi tabel SQL pada pertemuan berikutnya.

## 9. Pernyataan Penggunaan AI
Menggunakan AI (Gemini) untuk membantu menyusun struktur tahapan normalisasi UNF–3NF, format tabel spesifikasi kolom sesuai konvensi modul, dan kerangka laporan Markdown. Pengecekan kesesuaian dengan ERD P3 serta pengambilan bukti dilakukan secara mandiri.

## 10. Bukti Git
* **Tautan Repositori:** https://github.com/rizaldokurniawan8-bit/basisdata-25430052.git
* **Hash Commit (p04):** (isi_hash_7_digit_di_sini)

## Checklist
- [x] Identitas lengkap
- [x] Tujuan ditulis pakai bahasa sendiri
- [x] Ringkasan teori
- [x] Tangkapan layar Langkah Percobaan
- [x] Titik Analisis dijawab lengkap
- [x] Hasil Latihan (E)
- [x] Tugas Mandiri (Milestone)
- [x] Kesimpulan & Pembahasan
- [x] Pernyataan AI
- [x] Bukti Git
- [x] Berkas `p04_normalisasi_052.md` dan `laporan/p04_laporan_052.md` ter-push