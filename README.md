# Katalog Game

Aplikasi katalog game berbasis Flutter yang menampilkan daftar game gratis, detail spesifikasi minimum, game yang baru dirilis, daftar favorit, dan notifikasi saat ada game baru. Data game diambil secara dinamis dari [FreeToGame API](https://www.freetogame.com/api-doc).

Project ini merupakan pengembangan lanjutan dari proyek UTS Mobile Programming.

## Fitur

- **Beranda:** pencarian game berdasarkan judul secara real-time, filter kategori (Menembak, Balap, Strategi, Sport), slider game populer, dan daftar game terbaru.
- **Rilis:** daftar game yang dapat difilter berdasarkan bulan rilis dan platform (Semua, PC, Browser).
- **Favorit:** tandai game favorit dari daftar atau halaman detail. Data tersimpan meskipun aplikasi ditutup.
- **Informasi:** pengaturan notifikasi game baru, hapus seluruh favorit, dan informasi aplikasi.
- **Daftar Game:** seluruh katalog game dalam bentuk daftar.
- **Detail Game:** informasi game, tabel Minimum System Requirements (OS, Processor, Memory, Graphics, Storage), galeri screenshot, dan deskripsi yang dapat diperluas.
- **Notifikasi:** pemberitahuan lokal ketika ada game baru di katalog.
- **Mode offline:** jika koneksi gagal atau melewati batas waktu 6 detik, aplikasi memakai data lokal dari `assets/data/games.json`.

## Screenshot

<!-- Tambahkan screenshot di sini, misalnya di folder docs/ -->

## Teknologi

- Flutter dan Dart
- [http](https://pub.dev/packages/http) untuk permintaan ke API
- [readmore](https://pub.dev/packages/readmore) untuk deskripsi yang dapat diperluas
- [shared_preferences](https://pub.dev/packages/shared_preferences) untuk menyimpan favorit dan pengaturan
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) untuk notifikasi lokal

## Struktur Project

```
katalog_game/
├── assets/data/games.json          # Data lokal sebagai cadangan offline
├── lib/
│   ├── model/                      # Model data game dan detail
│   ├── viewmodel/                  # Service API, favorit, dan notifikasi
│   ├── view/                       # Halaman aplikasi
│   ├── widgets/                    # Komponen tampilan yang dipakai ulang
│   └── main.dart                   # Entry point dan konfigurasi routes
└── pubspec.yaml
```

## Cara Menjalankan

### Prasyarat

- Flutter SDK (versi stabil terbaru)
- Android Studio atau VS Code dengan extension Flutter
- Emulator Android atau perangkat fisik

### Langkah

1. Clone repository:
   ```bash
   git clone https://github.com/mabdulrohim-dev/katalog_game_uas.git
   cd katalog_game_uas
   ```
2. Pasang dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan aplikasi:
   ```bash
   flutter run
   ```

Pada Android 13 ke atas, aplikasi akan meminta izin notifikasi saat pertama kali dibuka. Izinkan agar fitur notifikasi dapat berjalan.

## Catatan Notifikasi

Notifikasi muncul ketika aplikasi mendeteksi game yang belum pernah tercatat sebelumnya. Pada pembukaan pertama, seluruh game dicatat tanpa notifikasi. Notifikasi dapat diaktifkan atau dinonaktifkan dari halaman **Info**.

## Sumber Data

- [FreeToGame API](https://www.freetogame.com/api-doc): daftar dan detail game.

## Pengembang

- **Nama:** Muhammad Abdul Rochim
- **NIM:** 240605110179
- **Kelas:** Mobile Programming Practicum
- **Jurusan:** Teknik Informatika, UIN Maulana Malik Ibrahim Malang
