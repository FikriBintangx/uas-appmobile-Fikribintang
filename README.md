<div align="center">

<a href="#galeri-aplikasi"><img src="assets/cards/hero.svg" alt="UAS APP MOBILE — FIKRI BINTANG PURNOMO — 1122140142" width="100%"></a>

**UAS Pemrograman Aplikasi Mobile** · Fikri Bintang Purnomo

[![Flutter](https://img.shields.io/badge/Flutter-Android-5655D6?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Auth_%26_FCM-Firebase-F5AA33?style=flat-square&logo=firebase&logoColor=white)](https://firebase.google.com/)
[![Python](https://img.shields.io/badge/API-Python%20Flask-252727?style=flat-square&logo=python&logoColor=white)](notification_api/)
[![MySQL](https://img.shields.io/badge/Database-MySQL-315caf?style=flat-square&logo=mysql&logoColor=white)](notification_api/)
[![CI](https://github.com/FikriBintangx/uas-appmobile-Fikribintang/actions/workflows/android.yml/badge.svg)](https://github.com/FikriBintangx/uas-appmobile-Fikribintang/actions)

[Galeri](#galeri-aplikasi) · [Fitur](#fitur) · [Arsitektur](#arsitektur) · [Jalankan](#menjalankan-project) · [Pengujian](#pengujian)

</div>

Aplikasi Android untuk komunikasi mahasiswa dan dosen, penerimaan notifikasi, serta pencatatan perjalanan. Dibangun sebagai proyek UAS dari Flutter, Firebase Authentication, Firebase Cloud Messaging, REST API Flask, MySQL, dan WebRTC.

Repository ini merupakan snapshot khusus UAS dari [latihanfirebase](https://github.com/FikriBintangx/latihanfirebase), commit [e0819c0](https://github.com/FikriBintangx/latihanfirebase/commit/e0819c0128d9e844d1ab640b159728635576c22a), yang kemudian diperbarui untuk UAS menjadi source versi **1.5.13+23**. Repository asal tetap terpisah.

**[Unduh tugas.apk (rilis terbaru)](https://github.com/FikriBintangx/uas-appmobile-Fikribintang/releases/latest/download/tugas.apk)** · [GitHub Release](https://github.com/FikriBintangx/uas-appmobile-Fikribintang/releases/latest)

## Galeri aplikasi

23 tangkapan layar langsung dari Android Emulator, diambil pada 30 Desember 2026. Dashboard terang, gelap dan tangkapan lens saat ditahan menunjukkan versi **1.5.8+18** dengan floating dock Liquid Glass; galeri fitur lainnya dari versi 1.5.6. Galeri menggunakan akun dan grup demo, kontak uji, serta koordinat GPS simulasi. Avatar pribadi disamarkan; tidak ada kredensial pengguna sungguhan.

### 01 / Dashboard & autentikasi

| Dashboard | Mode gelap | Login gelap |
|:--:|:--:|:--:|
| <a href="assets/screens/01-dashboard.png"><img src="assets/screens/01-dashboard.png" width="225" alt="Dashboard mode terang, dock Liquid Glass"></a> | <a href="assets/screens/13-dashboard-dark.png"><img src="assets/screens/13-dashboard-dark.png" width="225" alt="Dashboard mode gelap, dock Liquid Glass"></a> | <a href="assets/screens/15-login-emulator.png"><img src="assets/screens/15-login-emulator.png" width="225" alt="Login mode gelap"></a> |

| Login terang | Registrasi |
|:--:|:--:|
| <a href="assets/screens/16-login-light.png"><img src="assets/screens/16-login-light.png" width="225" alt="Login mode terang"></a> | <a href="assets/screens/17-register.png"><img src="assets/screens/17-register.png" width="225" alt="Registrasi akun"></a> |

| Lens ditahan dan digeser |
|:--:|
| <a href="assets/screens/23-dock-slide.png"><img src="assets/screens/23-dock-slide.png" width="225" alt="Lens Liquid Glass membesar saat gesture hold swipe"></a> |

### 02 / Tracker perjalanan

| Tracker terang | Tracker gelap | Riwayat perjalanan |
|:--:|:--:|:--:|
| <a href="assets/screens/02-tracker.png"><img src="assets/screens/02-tracker.png" width="225" alt="Tracker terang"></a> | <a href="assets/screens/14-tracker-dark.png"><img src="assets/screens/14-tracker-dark.png" width="225" alt="Tracker gelap"></a> | <a href="assets/screens/03-trip-history.png"><img src="assets/screens/03-trip-history.png" width="225" alt="Riwayat rute"></a> |

Peta interaktif menggunakan data © OpenStreetMap contributors. Rute 0,07 km dan empat titik GPS direkam dalam pengujian lokasi simulasi Android Emulator, kemudian disimpan ke riwayat perjalanan.

### 03 / Komunikasi

| Daftar chat | Percakapan | Lampiran |
|:--:|:--:|:--:|
| <a href="assets/screens/04-chat.png"><img src="assets/screens/04-chat.png" width="225" alt="Daftar chat"></a> | <a href="assets/screens/07-chat-room.png"><img src="assets/screens/07-chat-room.png" width="225" alt="Ruang percakapan"></a> | <a href="assets/screens/08-attachment-menu.png"><img src="assets/screens/08-attachment-menu.png" width="225" alt="Menu lampiran kamera galeri dokumen"></a> |

| Kontak | Grup baru | Cari pesan |
|:--:|:--:|:--:|
| <a href="assets/screens/05-new-chat.png"><img src="assets/screens/05-new-chat.png" width="225" alt="Pilih kontak"></a> | <a href="assets/screens/06-new-group.png"><img src="assets/screens/06-new-group.png" width="225" alt="Form grup baru"></a> | <a href="assets/screens/09-chat-search.png"><img src="assets/screens/09-chat-search.png" width="225" alt="Pencarian pesan"></a> |

### 04 / Pengelolaan grup

| Info grup | Ubah nama | Aksi anggota |
|:--:|:--:|:--:|
| <a href="assets/screens/18-group-info.png"><img src="assets/screens/18-group-info.png" width="225" alt="Info grup dengan admin"></a> | <a href="assets/screens/19-rename-group.png"><img src="assets/screens/19-rename-group.png" width="225" alt="Dialog ubah nama grup"></a> | <a href="assets/screens/20-group-member-actions.png"><img src="assets/screens/20-group-member-actions.png" width="225" alt="Menu jadikan admin dan keluarkan anggota"></a> |

| Jadikan admin | Bubarkan grup |
|:--:|:--:|
| <a href="assets/screens/21-promote-admin-confirm.png"><img src="assets/screens/21-promote-admin-confirm.png" width="225" alt="Konfirmasi jadikan admin"></a> | <a href="assets/screens/22-disband-confirm.png"><img src="assets/screens/22-disband-confirm.png" width="225" alt="Konfirmasi bubarkan grup"></a> |

### 05 / Notifikasi & profil

| Kotak masuk | Edit profil | Info teknis |
|:--:|:--:|:--:|
| <a href="assets/screens/10-inbox.png"><img src="assets/screens/10-inbox.png" width="225" alt="Kotak masuk notifikasi"></a> | <a href="assets/screens/11-profile.png"><img src="assets/screens/11-profile.png" width="225" alt="Edit profil mahasiswa"></a> | <a href="assets/screens/12-dashboard-more.png"><img src="assets/screens/12-dashboard-more.png" width="225" alt="Info teknis FCM token tertutup"></a> |

## Fitur

| Modul | Kemampuan |
| --- | --- |
| Firebase Auth | Registrasi, login email/password dan Google, sesi pengguna, validasi form |
| Notifikasi | Firebase Cloud Messaging, REST API, kotak masuk, status dibaca |
| Chat | Pesan pribadi dan grup, reply, reaksi, edit, hapus, indikator mengetik, pencarian langsung saat mengetik |
| Pengelolaan grup | Ubah nama, tambah/cabut admin, keluarkan anggota, dan bubarkan grup sesuai izin owner/admin; riwayat diarsipkan |
| Media | Kamera, galeri, dokumen, rekam voice note, waveform dan playback |
| Panggilan | Voice/video 1-on-1 dan grup melalui WebRTC, signaling backend |
| GPS Tracker | Peta, posisi GPS, marker stickman, jarak, durasi, pace, riwayat rute lokal, gradasi map transparan |
| UI | Tema terang/gelap, profil, floating dock Liquid Glass persisten (Chat / Tracker / Kotak Masuk), tahan dan geser lens, transisi horizontal tanpa fade; kontrol aplikasi menggunakan GlassButton dan GlassTextField asli, form validasi dan panel memakai shader kaca, tampilan responsif |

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
3. Untuk backend, ikuti [panduan API](notification_api/README.md) dan isi `notification_api/.env` dari contoh yang disediakan. Jalankan migrasi pada database development milikmu. Untuk versi 1.5.6, jalankan `schema_chat_group_admin.sql` sekali setelah `schema_chat_features.sql`; migrasi menambahkan peran admin dan penanda arsip grup tanpa menghapus pesan lama.

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5001
```

Untuk HP fisik, ganti URL dengan alamat backend yang dapat dijangkau HP. Default snapshot publik menunjuk ke emulator lokal agar tidak menghubungi server asal tanpa sengaja. APK rilis yang disediakan telah dibuild untuk backend pengujian UAS yang aktif saat pengujian; build mandiri memerlukan konfigurasi backend sendiri. Aset foto contoh diganti avatar netral; file konfigurasi yang belum di-commit, kredensial server, data HP dan screenshot mentah tidak disalin.

Pratinjau UI Liquid Glass dapat dijalankan tanpa login atau backend:
```bash
flutter run -d chrome -t tool/glass_review.dart
```
Tambahkan `?screen=profile&theme=dark` pada URL untuk profil demo gelap. Pratinjau ini bukan rilis APK dan tidak mengirim data akun.

**Liquid Glass 1.5.13:** Composer chat mengambang sebagai lapisan terdepan tanpa panel latar, tombol ikon berupa lingkaran dan tombol teks berupa kapsul. Filter kotak masuk menggunakan lens glass yang bisa ditahan dan digeser, dengan pemuatan ulang sekali saat dilepas. Waveform rekaman memperbarui area rekaman saja.

**Liquid Glass 1.5.12:** Tombol crystal glass transparan tanpa isi warna solid, distorsi refraksi paraxial di tepian, dan deformasi elastis ketika ditekan atau digeser dengan pegas saat dilepas. Warna aksen berpindah ke ikon/teks untuk kontras; pengaturan kurangi animasi dihormati.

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
| Flutter analyze dan tests pada source versi 1.5.13 | Bersih, 43 tes lulus, termasuk composer overlay, bentuk tombol, dan gestur segmented |
| Backend tests versi 1.5.6 | 9 lulus, termasuk MySQL disposable dan kontrol akses grup |
| Maestro login pada pengujian sebelumnya | Validasi email dan form kosong lulus |
| Perangkat fisik | iQOO 12 I2220, versi 1.5.6 terpasang |
| Android Emulator | Dock 1.5.8 terang/gelap, tap dan hold-swipe terverifikasi pada emulator; galeri 1.5.6 membuktikan live search, admin grup dan GPS simulasi |

Screenshot membuktikan navigasi dan tampilan menu, bukan pengukuran ulang semua fitur. Dialog pembubaran ditampilkan tanpa membubarkan grup. Panggilan nyata, perjalanan GPS baru, dan notifikasi ke tujuh akun pengguna nyata perlu didemonstrasikan terpisah.

---

<div align="center"><sub>UAS App Mobile · Flutter & Firebase · Fikri Bintang Purnomo</sub></div>
