# TargetBelajar

Aplikasi mobile sederhana berbasis Flutter untuk membantu mahasiswa mencatat target belajar mingguan, memantau penyelesaiannya, dan mengatur preferensi tampilan. Aplikasi menggunakan penyimpanan lokal sehingga data target dan pengaturan tetap tersedia ketika aplikasi ditutup dan dibuka kembali.

## Identitas Pengembang

| Keterangan | Data |
|---|---|
| Nama | Raihan Doan |
| NIM | C2483207005 |
| Kelas | PTI5A |
| Program Studi | Pendidikan Teknologi Informasi |

## Deskripsi Aplikasi

TargetBelajar dibuat untuk membantu pengguna merencanakan kegiatan belajar secara lebih teratur. Pengguna dapat masuk menggunakan nama tampilan, menyimpan sesi login melalui opsi **Ingat Saya**, menambahkan target beserta tenggat waktu, menandai target yang telah selesai, serta menghapus target yang tidak diperlukan.

Aplikasi juga menyediakan halaman pengaturan untuk memilih ukuran teks dan tema terang atau gelap. Sebagai pengembangan fitur, aplikasi menerapkan batas waktu sesi (*session expiration*). Pengguna dapat menentukan durasi sesi, melihat sisa waktu pada halaman utama, dan akan diarahkan kembali ke halaman login ketika sesi berakhir.

Seluruh data disimpan secara lokal pada perangkat menggunakan `shared_preferences`, tanpa memerlukan server.

## Teknologi yang Digunakan

- **Flutter** – framework untuk membangun antarmuka aplikasi mobile.
- **Dart** – bahasa pemrograman yang digunakan dalam pengembangan aplikasi.
- **shared_preferences** – paket untuk menyimpan data sederhana secara lokal dalam bentuk pasangan kunci dan nilai.
- **JSON (`dart:convert`)** – digunakan untuk melakukan serialisasi dan deserialisasi daftar target.

## Fitur Aplikasi

1. **Login dan Ingat Saya** – pengguna memasukkan nama tampilan. Apabila opsi Ingat Saya diaktifkan, nama dan informasi sesi disimpan agar pengguna dapat langsung masuk saat aplikasi dibuka kembali selama sesi belum kedaluwarsa.
2. **Daftar Target Belajar** – menampilkan seluruh target belajar yang telah dibuat pengguna.
3. **Tambah Target** – pengguna dapat menambahkan judul target dan menentukan tenggat menggunakan pemilih tanggal.
4. **Status Penyelesaian** – checkbox digunakan untuk menandai target sebagai selesai atau belum selesai.
5. **Hapus Target** – pengguna dapat menghapus target melalui dialog konfirmasi.
6. **Ringkasan Target** – AppBar menampilkan jumlah target selesai dibandingkan jumlah seluruh target.
7. **Pengaturan Tampilan** – pengguna dapat memilih ukuran teks kecil, sedang, atau besar serta tema terang atau gelap.
8. **Session Kedaluwarsa** – durasi sesi dapat diatur oleh pengguna. Sisa waktu ditampilkan pada halaman utama dan sesi diakhiri ketika batas waktu tercapai.
9. **Penyimpanan Persisten** – target dan preferensi tampilan disimpan secara lokal sehingga tidak hilang ketika aplikasi ditutup. Logout hanya menghapus data sesi, bukan target atau pengaturan.

## Rancangan Kunci Penyimpanan

Penyimpanan lokal dikelola melalui kelas `StorageService`. Nama kunci dibuat sebagai konstanta agar konsisten ketika data disimpan, dibaca, diperbarui, maupun dihapus.

| Kunci | Tipe Data | Kegunaan |
|---|---|---|
| `session_name` | String | Menyimpan nama tampilan pengguna apabila opsi Ingat Saya diaktifkan. |
| `session_login_at` | Integer | Menyimpan waktu login dalam bentuk timestamp milidetik. |
| `session_duration_minutes` | Integer | Menyimpan batas durasi sesi dalam menit. |
| `targets_json` | String | Menyimpan daftar target dalam format JSON. |
| `text_size` | String | Menyimpan pilihan ukuran teks: `kecil`, `sedang`, atau `besar`. |
| `is_dark_mode` | Boolean | Menyimpan status tema gelap (`true`) atau terang (`false`). |

## Screenshot Aplikasi

Screenshot berikut memperlihatkan tampilan dan fungsi utama aplikasi TargetBelajar. Simpan gambar dengan nama berkas yang tercantum di dalam folder `screenshots/` pada direktori utama proyek.

### 1. Halaman Login — `loginpage.png`

![Halaman Login TargetBelajar](screenshots/loginpage.png)

Halaman login merupakan tampilan awal bagi pengguna yang belum memiliki sesi aktif. Pengguna mengisi nama tampilan dan dapat mencentang opsi **Ingat Saya** agar sesi dapat dikenali ketika aplikasi dibuka kembali. Aplikasi tidak meminta password karena sistem login pada tugas ini hanya menggunakan nama tampilan dan penyimpanan lokal.

### 2. Halaman Utama — `frontpage.png`

![Halaman Utama TargetBelajar](screenshots/frontpage.png)

Halaman utama ditampilkan setelah pengguna berhasil masuk. Pada halaman ini terdapat ringkasan jumlah target yang telah selesai dibandingkan dengan total target. Pengguna juga dapat membuka menu pengaturan, keluar dari aplikasi, atau menambahkan target belajar.

### 3. Form Tambah Target — `tambahtugas.png`

![Form Tambah Target](screenshots/tambahtugas.png)

Tampilan ini digunakan untuk menambahkan target belajar baru. Pengguna mengisi judul target dan memilih tanggal tenggat. Setelah tombol simpan ditekan, data target disimpan melalui `StorageService` dan ditampilkan pada daftar target.

### 4. Halaman Pengaturan — `pengaturan.png`

![Halaman Pengaturan TargetBelajar](screenshots/pengaturan.png)

Halaman pengaturan menyediakan pilihan ukuran teks, tema terang atau gelap, dan durasi sesi. Setiap perubahan preferensi disimpan secara lokal sehingga pilihan pengguna tetap diterapkan ketika aplikasi dijalankan kembali.

### 5. Halaman Utama dengan Target — `frontpageisi.png`

![Halaman Utama dengan Daftar Target](screenshots/frontpageisi.png)

Tampilan ini menunjukkan halaman utama ketika pengguna telah menambahkan beberapa target belajar. Setiap target dilengkapi checkbox untuk mengubah status penyelesaian dan tombol hapus. Ringkasan pada AppBar akan menyesuaikan jumlah target yang selesai dan jumlah keseluruhan target.

## Instalasi dan Cara Menjalankan

### Persyaratan

- Flutter SDK dan Dart SDK telah terpasang.
- Android Studio atau Android SDK telah dikonfigurasi, atau tersedia perangkat Android untuk pengujian.
- Visual Studio Code atau editor kode lain (opsional).

### Langkah Menjalankan Aplikasi

1. Unduh atau clone repository proyek.

   ```bash
   git clone <URL_REPOSITORY>
   ```

2. Masuk ke direktori proyek.

   ```bash
   cd target_belajar
   ```

3. Ambil dependensi yang dibutuhkan.

   ```bash
   flutter pub get
   ```

4. Pastikan emulator atau perangkat Android terdeteksi.

   ```bash
   flutter devices
   ```

5. Jalankan aplikasi.

   ```bash
   flutter run
   ```

## Pengujian

Pengujian dilakukan terhadap fungsi login dan Ingat Saya, penambahan target, validasi input, perubahan status target, penghapusan target, persistensi data, pengaturan tampilan, logout, serta kedaluwarsa sesi. Pengujian sesi dapat dilakukan dengan mengatur durasi menjadi satu menit, kemudian mengamati countdown dan memastikan aplikasi kembali ke halaman login setelah waktu habis.

Hasil aktual pengujian perlu disesuaikan dengan pengujian yang benar-benar dilakukan pada emulator atau perangkat Android. Tabel pengujian lengkap dicantumkan pada laporan praktikum.

## Video Demonstrasi

**Link video:** https://youtu.be/QOPd2JJjS9c

Ganti placeholder tersebut dengan tautan video demonstrasi apabila video sudah diunggah dan diminta dalam pengumpulan.
