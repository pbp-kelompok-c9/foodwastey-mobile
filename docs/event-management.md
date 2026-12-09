# Event Management mobile

Halaman Acara tersedia melalui drawer dan tetap memakai `EventManagementScreen`, sehingga juga dapat dipasang pada tab Acara di `MainShell`.

## Fitur

- Daftar, pencarian, dan detail hanya tersedia setelah login. Pengunjung melihat ajakan Masuk tanpa mengambil data acara. Data layar dibersihkan saat logout atau akun berganti. API menolak akses baca tanpa autentikasi.

- Daftar acara dengan pencarian nama/lokasi, pagination, tarik untuk memuat ulang, serta tampilan loading, kosong, dan gagal.
- Detail acara menampilkan tanggal dalam WIB, lokasi, penyelenggara, dan deskripsi.
- EO dapat membuat acara dan mengubah atau menghapus acara miliknya. Superuser dapat mengelola semua acara. Staff biasa tidak otomatis mendapat hak EO.
- Form menampilkan pesan validasi backend pada field terkait. Tanggal baru tidak boleh di masa lalu; tanggal acara lama tetap dapat dipertahankan ketika field lain diedit.
- Alamat dapat diisi manual atau dipilih dari pencarian Nominatim melalui backend. Mengubah alamat manual menghapus koordinat lama agar tidak salah lokasi.
- Penghapusan meminta konfirmasi dan menampilkan alasan server jika acara masih memiliki laporan terkait.

## Endpoint DRF

| Method | Endpoint | Fungsi |
| --- | --- | --- |
| GET | `/api/events/?q=&page=` | Daftar/pencarian, 12 acara per halaman |
| POST | `/api/events/` | Membuat acara |
| GET | `/api/events/<id>/` | Detail acara |
| PATCH | `/api/events/<id>/` | Mengubah acara |
| DELETE | `/api/events/<id>/` | Menghapus acara tanpa laporan terkait |
| GET | `/api/events/locations/search/?q=` | Pencarian lokasi dengan token EO/superuser |

Respons pencarian lokasi menggunakan `name`, `latitude`, dan `longitude`. Semua request memakai `ApiClient` yang sama dengan autentikasi, termasuk header token dan penanganan sesi 401.

## Integrasi backend

Deploy perubahan backend sebelum memakai pencarian lokasi mobile. Endpoint `/events/locations/search/` pada situs web memakai session; aplikasi mobile memakai endpoint DRF baru di `/api/events/locations/search/` agar token dapat dikenali. Keduanya memakai fungsi pencarian, cache, dan pembatasan permintaan yang sama.

Backend juga mengirim `is_superuser` pada data akun. Field ini digunakan untuk tampilan tombol; keputusan izin tetap diperiksa oleh server. Setelah backend diperbarui, buka ulang aplikasi atau login ulang untuk menyegarkan data akun.

## Desain

- [Lo-Fi](event-mobile-lofi.svg)
- [Hi-Fi](event-mobile-hifi.svg)

Masing-masing mencakup daftar, detail, buat, edit, dan konfirmasi hapus. Contoh isi pada desain hanya ilustrasi; aplikasi mengambil data dari API.

## Pemeriksaan

Jalankan `flutter test` dan `flutter analyze`. Pengujian modul berada di `test/event_test.dart` dan mencakup zona waktu WIB, pagination/pencarian, method HTTP dan token, penolakan hapus, hak akses tombol, dan edit acara lama.

Uji di HP/emulator: login sebagai EO, buat acara, pastikan muncul pada situs web, edit, cari, dan hapus acara tanpa laporan. Coba peserta/nonpemilik dan acara yang telah memiliki laporan untuk memeriksa pembatasan akses. Pilih lokasi melalui pencarian dan pastikan koordinat tersimpan, lalu ubah alamat manual untuk memastikan koordinat dihapus.

## Penggunaan AI

Modul ini dikembangkan dengan bantuan ChatGPT untuk implementasi, peninjauan kontrak API, rancangan layar, dan pengujian. Hasil pengujian yang dicatat harus sesuai dengan pemeriksaan yang benar-benar dijalankan.
## Revisi UI dan akses — 9 Desember 2026

Mengikuti review kelompok: teks memakai `AppColors.inkDarker`, judul utama memakai bobot 900, informasi detail dikelompokkan dalam card `AppColors.white`, dan tanggal/lokasi/penyelenggara memakai `InputDecorator`. Judul appbar mengikuti kapitalisasi Detail Acara, Buat Acara, dan Edit Acara. Tema dan navigasi bersama tetap mengikuti komponen kelompok.

Endpoint baca dan form acara memerlukan login. Peserta hanya membaca; EO membuat dan mengelola miliknya; superuser dapat membuat dan mengelola semua acara tanpa grup EO. Staff biasa tidak otomatis menjadi EO.
