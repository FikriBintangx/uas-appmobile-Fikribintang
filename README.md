<div align="center">

<a href="#galeri-aplikasi"><img src="assets/cards/hero.svg" alt="Campus in motion — UAS App Mobile, Fikri Bintang" width="100%"></a>

**UAS Pemrograman Aplikasi Mobile** · Fikri Bintang Purnomo

[![Flutter](https://img.shields.io/badge/Flutter-Android-5655D6?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Auth_%26_FCM-Firebase-F5AA33?style=flat-square&logo=firebase&logoColor=white)](https://firebase.google.com/)
[![Python](https://img.shields.io/badge/API-Python%20Flask-252727?style=flat-square&logo=python&logoColor=white)](notification_api/)
[![MySQL](https://img.shields.io/badge/Database-MySQL-315caf?style=flat-square&logo=mysql&logoColor=white)](notification_api/)
[![CI](https://img.shields.io/badge/Source_CI-passed-238b57?style=flat-square)](https://github.com/FikriBintangx/latihanfirebase/actions/runs/52689829022)

[Galeri](#galeri-aplikasi) · [Fitur](#fitur) · [Arsitektur](#arsitektur) · [Jalankan](#menjalankan-project) · [Pengujian](#pengujian)

</div>

Aplikasi Android untuk komunikasi mahasiswa dan dosen, penerimaan notifikasi, serta pencatatan perjalanan. Dibangun sebagai proyek UAS dari Flutter, Firebase Authentication, Firebase Cloud Messaging, REST API Flask, MySQL, dan WebRTC.

Repository ini merupakan snapshot khusus UAS dari [latihanfirebase](https://github.com/FikriBintangx/latihanfirebase), commit [e0819c0](https://github.com/FikriBintangx/latihanfirebase/commit/e0819c0128d9e844d1ab640b159728635576c22a), versi **1.5.4+14**. Repository asal tetap terpisah.

<img src="assets/cards/metrics.svg" alt="Versi Android 1.5.4, 14 screenshot iQOO, 23 Flutter tests lulus" width="100%">

## Galeri aplikasi

14 tangkapan layar asli dari iQOO 12 (Android I2220), diambil pada 30 Desember 2026. Nama serta teks percakapan yang dikonfirmasi pemilik sebagai data demo ditampilkan. Email, nomor HP, NIM akun, foto wajah, lokasi GPS, waktu perjalanan pribadi, dan thumbnail tangkapan layar dari aplikasi lain tetap disamarkan. Foto login berasal dari pengujian emulator sebelumnya; bukan tangkapan layar HP pada sesi ini.

### 01 / Dashboard & autentikasi

| Dashboard | Mode gelap | Login · emulator |
|:--:|:--:|:--:|
| <a href="assets/screens/01-dashboard.png"><img src="assets/screens/01-dashboard.png" width="225" alt="Dashboard mode terang"></a> | <a href="assets/screens/13-dashboard-dark.png"><img src="assets/screens/13-dashboard-dark.png" width="225" alt="Dashboard mode gelap"></a> | <a href="assets/screens/15-login-emulator.png"><img src="assets/screens/15-login-emulator.png" width="225" alt="Validasi login dari emulator"></a> |

### 02 / Tracker perjalanan

| Tracker terang | Tracker gelap | Riwayat perjalanan |
|:--:|:--:|:--:|
| <a href="assets/screens/02-tracker.png"><img src="assets/screens/02-tracker.png" width="225" alt="Tracker terang"></a> | <a href="assets/screens/14-tracker-dark.png"><img src="assets/screens/14-tracker-dark.png" width="225" alt="Tracker gelap"></a> | <a href="assets/screens/03-trip-history.png"><img src="assets/screens/03-trip-history.png" width="225" alt="Riwayat rute"></a> |

Peta interaktif menggunakan data © OpenStreetMap contributors. Tampilan peta yang mengandung lokasi asli perangkat disamarkan; statistik yang terlihat merupakan hasil perjalanan tersimpan di aplikasi, bukan perjalanan yang baru dilakukan untuk screenshot ini.

### 03 / Komunikasi

| Daftar chat | Percakapan | Lampiran |
|:--:|:--:|:--:|
| <a href="assets/screens/04-chat.png"><img src="assets/screens/04-chat.png" width="225" alt="Daftar chat"></a> | <a href="assets/screens/07-chat-room.png"><img src="assets/screens/07-chat-room.png" width="225" alt="Ruang percakapan"></a> | <a href="assets/screens/08-attachment-menu.png"><img src="assets/screens/08-attachment-menu.png" width="225" alt="Menu lampiran kamera galeri dokumen"></a> |

| Kontak | Grup baru | Cari pesan |
|:--:|:--:|:--:|
| <a href="assets/screens/05-new-chat.png"><img src="assets/screens/05-new-chat.png" width="225" alt="Pilih kontak"></a> | <a href="assets/screens/06-new-group.png"><img src="assets/screens/06-new-group.png" width="225" alt="Form grup baru"></a> | <a href="assets/screens/09-chat-search.png"><img src="assets/screens/09-chat-search.png" width="225" alt="Pencarian pesan"></a> |

### 04 / Notifikasi & profil

| Kotak masuk | Edit profil | Info teknis |
|:--:|:--:|:--:|
| <a href="assets/screens/10-inbox.png"><img src="assets/screens/10-inbox.png" width="225" alt="Kotak masuk notifikasi"></a> | <a href="assets/screens/11-profile.png"><img src="assets/screens/11-profile.png" width="225" alt="Edit profil mahasiswa"></a> | <a href="assets/screens/12-dashboard-more.png"><img src="assets/screens/12-dashboard-more.png" width="225" alt="Info teknis FCM token tertutup"></a> |

## Fitur

| Modul | Kemampuan |
| --- | --- |
| Firebase Auth | Registrasi, login email/password dan Google, sesi pengguna, validasi form |
| Notifikasi | Firebase Cloud Messaging, REST API, kotak masuk, status dibaca |
| Chat | Pesan pribadi dan grup, reply, reaksi, edit, hapus, indikator mengetik, pencarian |
| Media | Kamera, galeri, dokumen, rekam voice note, waveform dan playback |
| Panggilan | Voice/video 1-on-1 dan grup melalui WebRTC, signaling backend |
| GPS Tracker | Peta, posisi GPS, marker stickman, jarak, durasi, pace, riwayat rute lokal |
| UI | Tema terang/gelap, profil, tampilan responsif |

## Arsitektur

```mermaid
flowchart LR
    A[Flutter Android] -->|Login| B[Firebase Auth]
    A -->|REST API| C[Flask API]
    C --> D[(MySQL)]
    C -->|Push melalui FCM| E[Firebase Cloud Messaging]
    E --> A
    A -->|WebRTC signaling| C
    A -->|GPS & lokasi| F[Tracker + penyimpanan lokal]
```

- `lib/`: aplikasi Flutter, layar, model, tema, API dan layanan notifikasi.
- `notification_api/`: Flask REST API, notifikasi, chat, panggilan, dan skema SQL.
- `notification_sender/`: contoh pengirim notifikasi dari beberapa platform.
- `test/`: tes Flutter; `.maestro/`: skenario UI.
- `.github/workflows/android.yml`: build dan pengujian Android CI.

## Menjalankan project

1. Pasang Flutter SDK sesuai versi workflow, Android SDK dan JDK.
2. Siapkan project Firebase untuk pengembangan sendiri; konfigurasi Auth Google/email dan Cloud Messaging. Gunakan konfigurasi client Firebase sesuai project milikmu, serta service account server yang disimpan lokal (jangan commit).
3. Untuk backend, ikuti [panduan API](notification_api/README.md) dan isi `notification_api/.env` dari contoh yang disediakan. Jalankan migrasi pada database development milikmu.

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5001
```

Untuk HP fisik, ganti URL dengan alamat backend yang dapat dijangkau HP. Default snapshot publik menunjuk ke emulator lokal agar tidak menghubungi server asal tanpa sengaja. Aset foto contoh diganti avatar netral; file konfigurasi yang belum di-commit, kredensial server, data HP dan screenshot mentah tidak disalin.

Build APK:

```bash
flutter analyze
flutter test
flutter build apk --release --dart-define=API_BASE_URL=http://10.0.2.2:5001
```

## Pengujian

| Bukti | Status |
| --- | --- |
| CI source commit e0819c0 | [Passed](https://github.com/FikriBintangx/latihanfirebase/actions/runs/52689829022) |
| Flutter analyze dan tests pada snapshot UAS | Bersih, 23 tes lulus |
| Backend unit tests pada snapshot UAS | 6 lulus (tanpa database) |
| Backend tests pada pengujian UAS sebelumnya | 8 lulus |
| Maestro login pada pengujian sebelumnya | Validasi email dan form kosong lulus |
| Perangkat fisik | iQOO 12 I2220, versi 1.5.4; 14 screenshot menu aktual |

Screenshot membuktikan navigasi dan tampilan menu, bukan pengukuran ulang semua fitur. Panggilan nyata, perjalanan GPS baru, dan notifikasi ke tujuh akun pengguna nyata perlu didemonstrasikan terpisah.

---

<div align="center"><sub>UAS App Mobile · Flutter & Firebase · Fikri Bintang Purnomo</sub></div>
