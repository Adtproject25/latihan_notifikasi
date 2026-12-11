# Tugas Aplikasi Mobile — Flutter Firebase Authentication dan Notifikasi

## Identitas Mahasiswa
- **Nama:** Aditiya Surya Putra
- **NIM:** 1124160148
- **Kelas:** TI SE M 24
- **Mata Kuliah:** Aplikasi Mobile

## Deskripsi Aplikasi

**belajar1** merupakan aplikasi Android yang dikembangkan menggunakan Flutter dengan integrasi Firebase. Aplikasi ini dibuat sebagai penerapan pembelajaran pengembangan aplikasi mobile, khususnya autentikasi pengguna dan pengelolaan sistem notifikasi.

Pengguna dapat masuk ke aplikasi menggunakan email dan kata sandi melalui Firebase Authentication.

Selain itu, aplikasi menggunakan Firebase Cloud Messaging (FCM) untuk menerima notifikasi dari Firebase Console maupun server backend melalui endpoint `POST /api/notifications`.

Notifikasi yang diterima dapat dibuka dengan mengetuk pemberitahuan sehingga aplikasi mengarahkan pengguna ke halaman Detail Notifikasi.

## Fitur Aplikasi

### 1. Firebase Authentication
- Login menggunakan email dan kata sandi.
- Autentikasi akun melalui Firebase.

### 2. Kirim Notifikasi
- Mengirim dan menerima notifikasi menggunakan FCM.
- Mendukung pengiriman melalui Firebase Console dan backend API.

### 3. Device Terdaftar
- Menampilkan informasi perangkat yang telah terhubung dengan layanan FCM.

### 4. Riwayat Notifikasi
- Menampilkan daftar notifikasi yang telah diterima aplikasi.

### 5. Detail Notifikasi
- Menampilkan informasi pemberitahuan ketika notifikasi diketuk.

## Pengujian Notifikasi

### Pengiriman Notifikasi dari Backend
- Notifikasi dikirim melalui server backend menggunakan endpoint `POST /api/notifications`.
- Backend meneruskan pesan ke Firebase Cloud Messaging.
- Notifikasi berhasil masuk dan diterima oleh perangkat Android.
- Pengguna dapat mengetuk notifikasi untuk membuka halaman Detail Notifikasi.

## Teknologi dan Tools Pengembangan

- **Flutter** — Framework pengembangan aplikasi mobile.
- **Dart** — Bahasa pemrograman.
- **Visual Studio Code** — Editor kode aplikasi.
- **Firebase Core** — Integrasi aplikasi dengan Firebase.
- **Firebase Authentication** — Autentikasi pengguna.
- **Firebase Cloud Messaging (FCM)** — Pengiriman dan penerimaan notifikasi.
- **Flutter Local Notifications** — Pengelolaan notifikasi lokal.
- **Backend API** — Layanan pengiriman notifikasi melalui server.

## Tujuan Pembuatan

Tugas ini bertujuan untuk memahami proses pengembangan aplikasi mobile menggunakan Flutter dan Firebase, mulai dari autentikasi pengguna hingga implementasi sistem notifikasi melalui Firebase Console dan backend.
