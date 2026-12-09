# 🍽️ FoodWastey 🗑️

Proyek Akhir Semester PBP C — Kelompok C9.

## 🌍 Landing Page

[Buka landing page FoodWastey](https://foodwastey.vercel.app) — halaman pengenalan FoodWastey berisi penjelasan aplikasi, tautan unduh APK Android, dan tautan ke versi web.

## Rilis Android

Setiap push ke `main` yang lolos analisis, tes, dan build menerbitkan APK di [GitHub Releases](https://github.com/pbp-kelompok-c9/foodwastey-mobile/releases/latest). Unduh `app-release.apk` di bagian **Assets**.

Sebelum rilis pertama, pengelola repo perlu mengisi lima Actions secrets: `KEYSTORE_BASE64` (isi keystore tim dalam Base64), `STORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`, dan `API_URL` (alamat HTTPS Django produksi). Build Android di Bitrise memakai nama secrets yang sama. Simpan keystore asli dan gunakan kembali untuk setiap pembaruan aplikasi.

## ℹ️ Deskripsi Aplikasi

FoodWastey Mobile adalah aplikasi versi mobile dari web [FoodWastey](https://github.com/pbp-kelompok-c9/foodwaste) yang dirancang untuk membantu mengurangi makanan terbuang pada acara melalui kerja sama dengan Event Organizer (EO). Aplikasi ini ditujukan untuk konser, acara keagamaan, kegiatan kampus, maupun acara berskala kecil. Makanan yang tidak termakan atau berlebih dapat dilaporkan oleh peserta agar penanganannya lebih teratur dan tidak langsung berakhir sebagai sampah.

Peserta yang sudah login dapat mengirim laporan ketersediaan makanan berisi foto, lokasi, jumlah porsi, tenggat waktu best before yang diketahui pelapor, dan opsi penjemputan. Admin dari pihak EO atau tim pengelola FoodWastey memeriksa laporan dan dapat menerima atau menolaknya apabila foto maupun informasi yang diberikan tidak sesuai ketentuan. Setelah laporan diterima dan kondisi makanan diperiksa, admin menentukan tindak lanjut berupa pengambilan, pengolahan, penjualan kembali, atau publikasi ulang untuk ditawarkan kepada peserta acara.

Nilai utama FoodWastey adalah menghubungkan laporan peserta dengan tindakan panitia dalam satu alur yang terpusat. Peserta mendapat cara praktis untuk melaporkan makanan, sementara EO dapat memantau ketersediaan dan proses penanganannya. Dengan demikian, aplikasi diharapkan membantu mengurangi makanan terbuang dan menjaga kebersihan lokasi setelah acara berakhir.

Alur aplikasi: peserta mengirim laporan → admin menerima atau menolak laporan → pemeriksaan dan penjemputan → admin menentukan penanganan atau menawarkan kembali makanan → selesai. Penerimaan laporan merupakan penerimaan untuk ditindaklanjuti, bukan sertifikasi kelayakan konsumsi. Kondisi makanan perlu diperiksa oleh petugas sebelum keputusan penanganan dibuat.

## ⚙️ Panduan Instalasi (Menjalankan Local)

Prasyarat: Flutter 3.50 atau lebih baru (Dart ^3.13.7).

```bash
flutter pub get

# Memakai situs web di PWS (default)
flutter run

# Memakai server Django lokal (jalankan `python manage.py runserver` di repo web)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000          # emulator Android
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000  # Flutter Web
```

## 👥 Anggota kelompok

| Nama | NPM | Program Studi | GitHub |
| --- | --- | --- | --- |
| Khansa Khairunnisa Haikal | 2506536465 | Sistem Informasi | [khansakkh](https://github.com/khansakkh) |
| Stefani Gwen Rolanda Tumbelaka | 2506594263 | Sistem Informasi | [stefanigwen14](https://github.com/stefanigwen14) |
| Muhammad Fatahillah Widodo | 2506623925 | Ilmu Komputer | [wmfatah](https://github.com/wmfatah) |
| Adinata Alaudin Pranaja | 2506656356 | Sistem Informasi | [adinatapranaja](https://github.com/adinatapranaja) |
| Angga Restha Rustyanto | 2506656444 | Ilmu Komputer | [AnggaRestha](https://github.com/AnggaRestha) |

## 💻 Modul dan PIC

Pembagian tanggung jawab pengembangan modul kelompok C9 adalah sebagai berikut.

| Modul | Deskripsi | PIC |
| --- | --- | --- |
| User & Authentication | Registrasi, login (termasuk Masuk dengan Google), logout, pengelolaan profil, hapus akun, serta direktori pengguna dengan kontak yang hanya terlihat oleh pengguna yang sudah login. | Adinata Alaudin Pranaja |
| Event Management | Membuat, melihat, mengubah, dan menghapus acara (CRUD) oleh EO, menampilkan detail acara, serta pencarian lokasi acara menggunakan Nominatim. | Khansa Khairunnisa Haikal |
| Food Waste Reporting | Membuat dan melihat laporan serta detail makanan sisa, meliputi foto, jenis makanan, jumlah porsi, tenggat best before, lokasi, dan opsi penjemputan. | Stefani Gwen Rolanda Tumbelaka |
| Food Waste Management | Memverifikasi dan menerima atau menolak laporan, memperbarui status penanganan, serta menentukan tindak lanjut berupa penjualan, pembagian, atau pengolahan makanan. | Angga Restha Rustyanto |
| Discovery & Dashboard | Pencarian dan penyaringan makanan, pengajuan pengambilan makanan beserta unggah bukti pengambilan, dashboard, serta statistik laporan dan penanganan makanan. | Muhammad Fatahillah Widodo |

## 👤 Peran dan target pengguna

| Peran | Target pengguna | Hak akses |
| --- | --- | --- |
| EO | Penyelenggara acara dalam Group `EO`, tanpa memerlukan staff | Membuat acara, mengubah/menghapus acara miliknya, dan membuat laporan. Tidak otomatis mendapat akses Kelola laporan. |
| Admin Mode | Staff pengelola laporan | Memeriksa foto dan informasi laporan, menerima atau menolak laporan, mengoordinasikan pengambilan, serta menentukan tindak lanjut makanan. |
| User Mode | Peserta acara yang sudah login | Melihat postingan, mengirim laporan ketersediaan makanan, dan mengajukan pengambilan makanan yang ditawarkan. |
| Pengunjung / Non-Role | Pengunjung yang belum login | Hanya melihat postingan; tidak dapat memposting laporan atau mengajukan pengambilan makanan. |

## 📲 Perbandingan aplikasi serupa

Surplus Indonesia dan Olio memiliki tujuan yang berkaitan dengan pengurangan pemborosan, tetapi pendekatannya berbeda dengan konsep FoodWastey.

| Aplikasi | Fokus dan mekanisme | Pembeda konsep FoodWastey |
| --- | --- | --- |
| Surplus Indonesia | Marketplace untuk penjualan stok berlebih dari mitra usaha kepada pelanggan. Mitra mengunggah produk melalui Surplus Merchant, sementara pelanggan membeli produk yang ditawarkan. Sumber: [Surplus Mitra](https://surplus.id/mitra/). | FoodWaste berangkat dari laporan peserta dalam suatu acara. Peserta dapat melaporkan makanan, lalu EO memeriksa dan menentukan tindak lanjutnya, termasuk opsi selain penjualan. |
| Olio | Berbagi makanan dan barang dalam komunitas lokal. Olio juga memiliki program Food Waste Heroes untuk pengambilan dan redistribusi makanan surplus dari bisnis. Sumber: [Olio](https://olioapp.com/en/) dan [Food Waste Heroes](https://olioapp.com/business/food-waste-heroes-programme/). | FoodWaste dirancang dengan acara sebagai pusat koordinasi: laporan peserta diteruskan ke admin EO untuk diperiksa, dijemput, dan ditangani atau ditawarkan kembali kepada peserta. |

Pembeda yang diusulkan adalah alur **peserta melapor → EO memoderasi → EO mengoordinasikan penanganan** dalam konteks acara yang sama. Perbandingan ini menekankan fokus rancangan FoodWaste, bukan klaim bahwa kompetitor tidak dapat melayani skala besar atau kegiatan katering.

## 🌐 Alur Integrasi Data

Data aplikasi tetap tersimpan di situs web Django [FoodWastey](https://github.com/pbp-kelompok-c9/foodwaste) yang di-deploy di PWS. Aplikasi mobile tidak menyimpan data statis; semua data diambil dan dikirim lewat web service Django REST Framework (DRF).

1. **Endpoint DRF di proyek Django.** Setiap modul menambahkan serializer dan view DRF di app Django-nya, lalu didaftarkan di bawah prefix `/api/`. Serializer memakai ulang validasi form yang sama dengan situs web sehingga aturan data di web dan mobile selalu sama.
2. **Login dan token.** Aplikasi mengirim `POST /api/auth/login/`. Django memeriksa username dan password, lalu mengembalikan token DRF (`rest_framework.authtoken`) beserta data akun dan perannya. Token disimpan di perangkat (`shared_preferences`) sehingga pengguna tetap login saat aplikasi dibuka ulang (dipulihkan lewat `GET /api/auth/me/`).
3. **Request terautentikasi.** `ApiClient` (`lib/core/api_client.dart`) otomatis menambahkan header `Authorization: Token <token>` ke setiap request. Di Django, `TokenAuthentication` mengenali pengguna sehingga `request.user` dan permission (EO, Admin) sama seperti di situs web.
4. **Pengolahan JSON.** Respons JSON di-decode, lalu diubah menjadi model Dart (mis. `Account.fromJson`) dan ditampilkan dengan widget. Error validasi DRF (`{"field": ["pesan"]}`) ditampilkan di bawah input yang bersangkutan.
5. **Sinkron dengan web.** Karena web dan mobile memakai database yang sama, data yang diubah di aplikasi langsung terlihat di situs web, dan sebaliknya.

Untuk modul lain, gunakan klien yang sama: `context.read<AuthService>().api.get('/api/...')`.

### Daftar endpoint

**User & Authentication** (`authentication/api_views.py`)

| Method | Endpoint | Akses | Fungsi |
| --- | --- | --- | --- |
| POST | `/api/auth/register/` | Publik | Registrasi akun (`username`, `email`, `password1`, `password2`) |
| POST | `/api/auth/login/` | Publik | Login, mengembalikan `token` dan `user` (termasuk peran `is_eo`, `is_admin`) |
| POST | `/api/auth/logout/` | Login | Logout dan mencabut token |
| GET | `/api/auth/me/` | Login | Akun sendiri (memulihkan sesi saat aplikasi dibuka) |
| GET | `/api/auth/profile/` | Login | Profil sendiri termasuk kontak (nomor HP, ID LINE) |
| PATCH | `/api/auth/profile/` | Login | Ubah profil (`display_name`, `city`, `bio`, `phone`, `line_id`); hanya field yang dikirim yang berubah |
| POST | `/api/auth/delete-account/` | Login | Hapus akun dengan konfirmasi `confirm_username`; ditolak untuk admin dan akun yang masih memiliki acara |
| GET | `/api/auth/users/?q=&kota=&page=` | Publik | Direktori pengguna aktif (12 per halaman) beserta daftar kota; kontak hanya dikirim bila sudah login |
| GET | `/api/auth/users/<username>/` | Publik | Profil publik pengguna; kontak hanya dikirim bila sudah login |

Halaman Flutter modul ini: Masuk, Daftar, Profil saya, Ubah profil, Hapus akun, Direktori pengguna, dan Detail pengguna. Bila request modul mana pun mendapat respons 401 (token dicabut atau akun dihapus), sesi di aplikasi otomatis diakhiri.

<!-- Modul lain: tambahkan tabel endpoint masing-masing di bawah ini. -->
**Food Waste Reporting** (`food_waste_reporting/api_views.py`)

| Method | Endpoint | Akses | Fungsi |
| --- | --- | --- | --- |
| GET | `/api/reports/?name=<text>/` | Login | Menampilkan laporan yang dibuat oleh pengguna yang sudah login beserta query nama (jika ada) |
| POST | `/api/reports/` | Login | Membuat laporan baru melalui Report Form Page |
| GET | `/api/reports/<uuid>/` | Login | Menampilkan detail dari laporan tertentu melalui Report Detail Page |
| PATCH | `/api/reports/<uuid>/` | Login | Memperbarui laporan yang sudah dibuat secara parsial (tergantung field yang diganti) melalui tombol Edit di Report Detail Page |
| DELETE | `/api/reports/<uuid>/` | Login | Menghapus laporan yang sudah dibuat melalui tombol Hapus di Report Detail Page |
| PUT | `/api/reports/<uuid>/` | Login | (tidak digunakan dalam aplikasi ini, tetapi bisa digunakan untuk memperbarui informasi laporan secara keseluruhan) |

Halaman Flutter modul ini: Report List Screen (Laporan Anda), Report Detail Page (Detail Laporan), Report Form (Buat Laporan/Edit Laporan). Semua halaman pada fitur ini hanya bisa diakses apabila pengguna sudah login. Jika belum, pengguna akan diarahkan untuk masuk terlebih dahulu.

**Food Waste Management** (`food_waste_management/api_views.py`)
| Method | Endpoint | Akses | Fungsi |
| --- | --- | --- | --- |

Halaman Flutter modul ini:

**Event Management** (`event_management/api_views.py`)

| Method | Endpoint | Akses | Fungsi |
| --- | --- | --- | --- |
| GET | `/api/events/?q=&page=` | Login | Daftar/pencarian acara dan pagination |
| GET | `/api/events/<id>/` | Login | Detail acara |
| POST | `/api/events/` | EO atau superuser | Membuat acara dengan akun pengirim sebagai penyelenggara |
| PATCH | `/api/events/<id>/` | EO pemilik atau superuser | Mengubah acara |
| DELETE | `/api/events/<id>/` | EO pemilik atau superuser | Menghapus acara yang belum mempunyai laporan terkait |
| GET | `/api/events/locations/search/?q=` | EO atau superuser | Pencarian lokasi acara |

Halaman Flutter modul ini: Acara, Detail Acara, Buat Acara, dan Edit Acara, dengan dialog konfirmasi hapus. Pengunjung harus masuk sebelum melihat data acara. Logout membersihkan data acara dari layar. Superuser Django dapat membuat dan mengelola acara tanpa grup EO; staff biasa tidak otomatis mendapat hak EO.

**Discovery & Dashboard** (`discovery_dashboard/api_views.py`)
| Method | Endpoint | Akses | Fungsi |
| --- | --- | --- | --- |

Halaman Flutter modul ini:

### Branch

Setiap modul dikerjakan di branch `feature/<modul>` lalu digabung ke `main`, mengikuti repositori web.

| Modul | Branch |
| --- | --- |
| User & Authentication | `feature/authentication` |
| Food Waste Reporting | `feature/food-waste-reporting` |
| Food Waste Management | `feature/food-waste-management` |
| Event Management | `feature/event-management-mobile` |
| Discovery & Dashboard | `discovery-dashboard` |
| Bottom Navbar | `feature/bottom-navbar` |

## 🎨 Desain Figma

[Desain FoodWastey di Figma](https://www.figma.com/design/wSGPDUl78i7Bzpfz7zeWil/Untitled?node-id=0-1&t=KkgO6a6FgNbzobOW-1)

## ⬇️ Tautan APK

[Unduh APK Android — Revisi QC 9 Desember (1.0.2+3)](https://github.com/pbp-kelompok-c9/foodwastey-mobile/releases/download/v1.0.2-preview.3/app-release.apk) · [Catatan rilis](https://github.com/pbp-kelompok-c9/foodwastey-mobile/releases/tag/v1.0.2-preview.3).

APK revisi QC 9 Desember (1.0.2+3) dibangun dari `main` setelah semua revisi QC UI digabung (Auth, Discovery & Dashboard, Event), lolos analisis Flutter, 37 tes otomatis, dan build Android di GitHub Actions (tautan build ada di catatan rilis). Versi sebelumnya: [1.0.1+2](https://github.com/pbp-kelompok-c9/foodwastey-mobile/releases/tag/v1.0.1-preview.2) · [Build Bitrise untuk revisi 1.0.1+2](https://app.bitrise.io/app/ce0fe767-3a51-4758-8eba-2af0aa942e42/build/023b7f6e-009e-4959-a772-d2019182f7bf?tab=artifacts). Backend lulus 229 tes Django dan versi terbarunya sudah ter-deploy ke PWS. Pengujian di perangkat fisik belum dilakukan.

## Pengembangan Modul & AI Disclosure
### Event Management

Modul Acara menyediakan daftar dan pencarian, detail, tambah/edit, serta hapus acara melalui API Django REST Framework. Daftar, pencarian, dan detail acara memerlukan login. Peserta yang sudah login dapat membaca acara; EO dapat membuat acara dan mengubah/menghapus acara miliknya; superuser Django dapat membuat dan mengelola semua acara meskipun tidak menjadi anggota grup EO. Status staff saja tidak memberi hak kelola acara. Waktu ditampilkan dalam WIB. [Endpoint, desain, dan panduan integrasi](docs/event-management.md).

**Penyesuaian desain:** mengikuti DM Sans dan palet kelompok, memakai `AppColors.inkDarker` untuk teks, card `AppColors.white` untuk informasi detail, serta judul appbar Acara, Detail Acara, Buat Acara, dan Edit Acara.

**AI Disclosure:** ChatGPT digunakan untuk saran desain, perbaikan kode, dan pengujian.

### Food Waste Reporting

Setiap User yang sudah terautentikasi dapat melakukan operasi CRUD untuk laporan. User terautentikasi dapat membuat laporan dari halaman utama Laporan dengan mengklik tombol "+ Buat Laporan" dengan melakukan input foto, Nama Makanan, Porsi (maksimal 1000, jika lebih banyak disarankan membuat laporan terpisah), Waktu Kedaluwarsa, Lokasi spesifik letak sisa makanan yang dilaporkan, Event (terintegrasi dengan modul Event, sehingga EO harus membuat Event sebelum pelapor dapat melaporkan), Opsi Penjemputan (diantar/ambil sendiri), serta Deskripsi Tambahan. Setelah ditambahkan, User dapat melihat feedback bahwa Laporan sudah ditambahkan dan laporan akan muncul sebagai kartu pada halaman utama Laporan. Laporan yang ditampilkan pada halaman utama Laporan hanya laporan yang dilaporkan oleh User yang sedang terautentikasi tersebut.

**AI Disclosure:** Modul ini dibantu pengembangannya dengan Claude AI. Claude membantu dalam hal Backend DRF, UI Flutter (membuatkan _broilerplate code_ untuk _screens_ dan sistem _upload_ foto yang tetap disesuaikan supaya sesuai dengan fungsional yang diharapkan dengan beberapa iterasi *prompting* jika diperlukan), serta proses _debugging_. Ketika saya menggunakan AI, terdapat beberapa keterbatasan seperti AI tidak tahu konteks pasti bagian modul yang saya kerjakan sehingga diperlukan beberapa iterasi _prompting_ sampai semuanya sesuai dengan fungsional yang ditujukan. [Log chat lengkap penggunaan AI dapat dilihat di sini.](https://claude.ai/share/348be194-200a-45be-a2d1-f14aa9fbabbb)

Gemini juga digunakan untuk pembentukan tests pada modul ini. Ketika test yang dibuat Gemini tidak berhasil, dilakukan iterasi berkali-kali supaya testnya lolos semua, lalu kode diganti baik dari struktur test maupun kode screen yang sudah ada. [Log chat lengkap penggunaan AI dapat dilihat di sini.](https://share.gemini.google/Zc43spUBhZde)

### User & Authentication

Modul ini menyediakan halaman Masuk, Daftar Akun, Profil Saya, Ubah Profil, Hapus Akun, Direktori Pengguna, dan Detail Pengguna. Login memakai token DRF yang disimpan di perangkat, sehingga sesi dipulihkan otomatis saat aplikasi dibuka ulang; bila koneksi gagal, token tidak dihapus dan beranda menampilkan tombol coba lagi. `ApiClient` dipakai bersama semua modul dan otomatis mengakhiri sesi bila server membalas 401. Form divalidasi di aplikasi sebelum dikirim, error dari server ditampilkan di bawah kolom yang bersangkutan, dan setiap aksi memberi umpan balik lewat SnackBar. Kontak (nomor HP dan ID LINE) di direktori hanya dikirim server ke pengguna yang sudah login. Modul ini juga menyiapkan kerangka bersama aplikasi: tema, drawer, dan bottom navigation bar.

**AI Disclosure:** Dalam pengerjaan modul dan proyek ini, saya menggunakan kecerdasan buatan (AI) secara terbatas sebagai alat bantu belajar. Penggunaannya mencakup: (1) brainstorming ide dan pendekatan awal; (2) meminta penjelasan konsep dan langkah-langkah pengerjaan secara bertahap (step by step); serta (3) meminta saran dan alternatif solusi untuk kendala atau error yang saya temui pada kode saya.

Seluruh keputusan akhir, penulisan dan penyesuaian kode, pengujian, serta pemahaman terhadap hasil akhir tetap saya lakukan sendiri. Saya telah memeriksa dan memahami setiap saran dari AI sebelum menggunakannya, dan saya bertanggung jawab penuh atas seluruh isi pekerjaan ini.

### Food Waste Management

### Discovery & Dashboard
