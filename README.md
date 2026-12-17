# 🕌 Jelajah Pesantren Indonesia

**Jelajah Pesantren Indonesia** (Pesantren App) adalah aplikasi direktori pesantren Indonesia berbasis *mobile* yang dikembangkan menggunakan Flutter dan bahasa pemrograman Dart. Aplikasi ini merupakan pengembangan berkelanjutan dari tugas UTS menjadi versi UAS dengan penambahan autentikasi lokal, profil pengguna, halaman detail pesantren, daftar favorit, riwayat pencarian, integrasi Google Maps, serta fitur unduh detail pesantren dalam format dokumen PDF.

Aplikasi ini memiliki antarmuka modern bertema hijau *teal* (*dark teal* `#1A6B5A` dan *light green* `#E8F5E9`), menyajikan data pesantren di seluruh Indonesia secara *real-time* dari API terbuka Kementerian Agama, serta mendukung penyimpanan data personal pengguna secara lokal menggunakan `SharedPreferences`.

## ✨ Fitur Utama

### Fitur Inti (UTS — Dipertahankan)
- **Daftar Provinsi** — Menampilkan seluruh daftar provinsi di Indonesia yang diurutkan secara alfabetis A–Z.
- **Daftar Kabupaten/Kota** — Menampilkan daftar kabupaten/kota berdasarkan provinsi yang dipilih, diurutkan secara alfabetis A–Z.
- **Daftar Pesantren** — Menampilkan daftar pesantren berdasarkan kabupaten/kota yang dipilih dengan kartu ringkas berisi nama pesantren dan NSPP.
- **Pencarian *Real-Time*** — Kolom pencarian berbentuk kapsul pada halaman Provinsi, Kabupaten/Kota, dan Pesantren untuk menyaring data secara instan.
- **Navigasi Wilayah Bertingkat** — Alur penelusuran terstruktur dari Provinsi → Kabupaten/Kota → Pesantren → Detail Pesantren.
- **Pengurutan Alfabetis & Sanitasi Data** — Data diurutkan otomatis A–Z dan dibersihkan pada *class model* (`Pesantren.fromJson`).
- **Penanganan *State* Asinkron** — Widget `FutureBuilder` menampilkan indikator *loading*, daftar data (*success*), keterangan data kosong, serta pesan *error* jaringan yang informatif.

### Fitur & Halaman Baru (UAS)
- **Halaman Autentikasi (`LoginPage` & `AuthGate`)** — Mendukung fitur **Masuk** (*Login*), **Daftar Akun Baru** (*Register*), dan **Masuk sebagai Tamu** (*Guest Mode*) dengan pengecekan sesi otomatis saat aplikasi dibuka.
- **Beranda Modern & Menu *Dropdown* Titik Tiga (`ProvinsiPage`)** — *Header* gradien bertema *Jelajah Pesantren Indonesia*, lencana sapaan pengguna (`Halo, <Nama>`), serta menu titik tiga untuk mengakses **Profil Saya**, **Pesantren Favorit**, **Riwayat Pencarian**, **Tentang Aplikasi**, **Bantuan**, dan **Keluar**.
- **Halaman Profil Saya (`ProfilPage`)** — Menampilkan avatar inisial, informasi akun (nama, email, nomor telepon, kota/domisili, status pengguna), statistik jumlah Pesantren Favorit dan Riwayat Pencarian yang interaktif, fitur **Edit Profil**, serta tombol **Keluar / Masuk Akun**.
- **Halaman Detail Pesantren (`DetailPesantrenPage`)** — Menampilkan rincian lengkap satu pesantren meliputi `Nama Pesantren`, `NSPP`, `Pengasuh / Kyai`, `Alamat`, `Kabupaten / Kota`, dan `ID Pesantren`.
- **Integrasi Google Maps** — Tombol **Buka di Google Maps** untuk membuka lokasi pesantren secara langsung berdasarkan nama, alamat, dan kabupaten/kota.
- **Unduh Dokumen PDF & Notifikasi** — Tombol **Unduh PDF** untuk membuat dan menyimpan ringkasan detail pesantren dalam format PDF A4 beserta notifikasi `SnackBar` saat dokumen berhasil diunduh.
- **Halaman Pesantren Favorit (`FavoritPage`)** — Menyimpan daftar pesantren pilihan pengguna secara lokal dengan dukungan hapus per item (*swipe-to-dismiss* atau tombol ikon hati) maupun hapus semua favorit.
- **Halaman Riwayat Pencarian (`RiwayatPage`)** — Merekam aktivitas penelusuran provinsi, kabupaten/kota, dan pesantren secara otomatis lengkap dengan *badge* kategori dan keterangan waktu relatif.

## 🛠️ Teknologi dan Package

| Teknologi / Package | Versi / Keterangan | Kegunaan |
| ------------------- | ------------------ | -------- |
| Flutter | SDK | *Framework* untuk membangun aplikasi *mobile* lintas platform. |
| Dart | SDK `^3.13.2` | Bahasa pemrograman utama aplikasi. |
| `http` | `^1.2.0` | Mengirim permintaan HTTP GET secara *asynchronous* ke REST API. |
| `shared_preferences` | `^2.3.0` | Menyimpan sesi pengguna, akun terdaftar, favorit, dan riwayat secara persisten di penyimpanan lokal. |
| `url_launcher` | `^6.2.0` | Membuka tautan pencarian Google Maps secara eksternal di aplikasi/browser. |
| `pdf` | `^3.11.1` | Membuat dokumen PDF A4 berisi rincian informasi pesantren secara programatis. |
| `printing` | `^5.13.4` | Menampilkan pratinjau dan dialog simpan/cetak dokumen PDF bawaan sistem. |
| `dart:convert` | Built-in | Mengonversi data JSON dari API dan penyimpanan lokal ke objek Dart. |
| Material Design 3 | Built-in | Sistem desain antarmuka modern bertema hijau *teal*. |

## 🌐 Sumber Data API

Aplikasi ini menggunakan **API Pesantren Indonesia** (bersumber dari data Kementerian Agama RI) sebagai sumber data utama:

| Endpoint | Kegunaan |
| -------- | -------- |
| `GET /provinsi.json` | Mengambil seluruh daftar provinsi di Indonesia. |
| `GET /kabupaten/{id_provinsi}.json` | Mengambil daftar kabupaten/kota per provinsi. |
| `GET /pesantren/{id_kabupaten}.json` | Mengambil daftar pesantren per kabupaten/kota. |

Base URL: `https://api-pesantren-indonesia.vercel.app`

## 📂 Struktur Proyek

Struktur file utama aplikasi **Jelajah Pesantren Indonesia**:

```text
lib/
├── main.dart
├── models/
│   ├── provinsi.dart
│   ├── kabupaten.dart
│   └── pesantren.dart
├── services/
│   ├── api_service.dart
│   ├── local_storage_service.dart
│   └── pdf_service.dart
└── views/
    ├── login_page.dart
    ├── provinsi_page.dart
    ├── kabupaten_page.dart
    ├── pesantren_page.dart
    ├── detail_pesantren_page.dart
    ├── profil_page.dart
    ├── favorit_page.dart
    └── riwayat_page.dart

android/app/src/main/AndroidManifest.xml
pubspec.yaml
README.md
```

Keterangan:

- `lib/main.dart` — Titik masuk aplikasi, konfigurasi tema global Material Design 3 (*dark teal* & *light green*), serta widget `AuthGate` untuk pengecekan sesi awal.
- `lib/models/provinsi.dart` — Model data provinsi dan pemetaan JSON.
- `lib/models/kabupaten.dart` — Model data kabupaten/kota dan pemetaan JSON.
- `lib/models/pesantren.dart` — Model data pesantren, pemetaan JSON, dan sanitasi data (`nama`, `kyai`).
- `lib/services/api_service.dart` — Pengambilan data provinsi, kabupaten/kota, dan pesantren dari REST API.
- `lib/services/local_storage_service.dart` — Pengelolaan autentikasi lokal, sesi pengguna, profil, daftar favorit, dan riwayat pencarian menggunakan `SharedPreferences`.
- `lib/services/pdf_service.dart` — Pembuatan dan ekspor dokumen PDF detail pesantren.
- `lib/views/login_page.dart` — Halaman autentikasi (Masuk, Daftar, dan Masuk sebagai Tamu).
- `lib/views/provinsi_page.dart` — Halaman beranda daftar provinsi dengan kolom pencarian, sapaan pengguna, dan menu *dropdown* titik tiga.
- `lib/views/kabupaten_page.dart` — Halaman daftar kabupaten/kota dengan fitur pencarian dan pencatatan riwayat.
- `lib/views/pesantren_page.dart` — Halaman daftar pesantren dengan pencarian *real-time* dan ringkasan NSPP.
- `lib/views/detail_pesantren_page.dart` — Halaman detail pesantren lengkap dengan tombol Google Maps, Favorit, dan Unduh PDF.
- `lib/views/profil_page.dart` — Halaman profil pengguna, statistik favorit/riwayat, Edit Profil, dan Keluar akun.
- `lib/views/favorit_page.dart` — Halaman daftar pesantren favorit yang disimpan pengguna.
- `lib/views/riwayat_page.dart` — Halaman riwayat penelusuran provinsi, kabupaten/kota, dan pesantren.
- `android/app/src/main/AndroidManifest.xml` — Konfigurasi `<queries>` untuk membuka tautan `https` dan `geo` (Google Maps).
- `pubspec.yaml` — Konfigurasi proyek dan dependensi *package*.

## 🏗️ Arsitektur Aplikasi

Aplikasi ini menggunakan pola arsitektur modular **Model-View-Service**:

```text
┌───────────────────────────────────────────────────────────┐
│                          Views                            │
│  (login_page, provinsi_page, kabupaten_page,              │
│   pesantren_page, detail_pesantren_page, profil_page,     │
│   favorit_page, riwayat_page)                             │
│         ↕ Menyajikan antarmuka & interaksi pengguna       │
├───────────────────────────────────────────────────────────┤
│                         Services                          │
│  • api_service.dart (HTTP REST API)                       │
│  • local_storage_service.dart (Sesi, Profil, Favorit,     │
│    Riwayat via SharedPreferences)                         │
│  • pdf_service.dart (Generate & Unduh PDF)                │
│         ↕ Mengolah data & logika bisnis                   │
├───────────────────────────────────────────────────────────┤
│                          Models                           │
│  (provinsi, kabupaten, pesantren)                         │
│         ↕ Pemetaan & sanitasi objek data                  │
├───────────────────────────────────────────────────────────┤
│                 Sumber Data Eksternal & Lokal             │
│  • API: api-pesantren-indonesia.vercel.app                │
│  • Lokal: SharedPreferences & Google Maps Intent          │
└───────────────────────────────────────────────────────────┘
```

## 🚀 Cara Menjalankan Aplikasi

### 1. Persiapan

Pastikan perangkat pengembangan telah memiliki:

- Flutter SDK
- Dart SDK yang sesuai dengan versi Flutter
- Android Studio atau Visual Studio Code
- Android Emulator atau perangkat Android fisik
- Git (untuk mengkloning repositori)

### 2. Clone Repositori

Buka terminal, kemudian jalankan perintah berikut:

```bash
git clone https://github.com/renand01/JelajahPesantrenIndonesia.git
```

Masuk ke direktori proyek:

```bash
cd JelajahPesantrenIndonesia
```

### 3. Instal Dependensi

Jalankan perintah berikut untuk mengunduh *package* yang dibutuhkan:

```bash
flutter pub get
```

### 4. Periksa Konfigurasi Flutter

Pastikan instalasi Flutter telah siap:

```bash
flutter doctor
```

### 5. Jalankan Aplikasi

Hubungkan perangkat Android atau nyalakan emulator, lalu jalankan:

```bash
flutter run
```

### 6. Build APK (Opsional)

Untuk membuat berkas APK rilis yang dapat dipasang pada perangkat Android, jalankan:

```bash
flutter build apk --release
```

Berkas APK hasil kompilasi akan tersedia di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 📱 Penggunaan Aplikasi

1. Buka aplikasi **Jelajah Pesantren Indonesia**.
2. Pada halaman **Masuk / Daftar**, daftarkan akun baru melalui tab **Daftar**, masuk dengan akun terdaftar, atau pilih **Masuk sebagai Tamu**.
3. Pada halaman beranda (**Provinsi**), jelajahi daftar provinsi atau gunakan kolom pencarian untuk mencari provinsi tertentu.
4. Ketuk menu titik tiga (`⋮`) di pojok kanan atas untuk mengakses **Profil Saya**, **Pesantren Favorit**, **Riwayat Pencarian**, **Tentang Aplikasi**, **Bantuan**, atau **Keluar**.
5. Pilih salah satu provinsi untuk melihat daftar **Kabupaten/Kota**, lalu pilih kabupaten/kota untuk melihat daftar **Pesantren**.
6. Ketuk salah satu kartu pesantren untuk membuka halaman **Detail Pesantren** (Nama, NSPP, Pengasuh/Kyai, Alamat, Kabupaten/Kota, dan ID Pesantren).
7. Pada halaman detail, pengguna dapat menekan **Buka di Google Maps** untuk melihat lokasi, **Tambah/Hapus Favorit** untuk menyimpan pesantren pilihan, atau **Unduh PDF** untuk menyimpan informasi pesantren sebagai berkas PDF.

## 🎓 Informasi Proyek

- **Nama Aplikasi:** Jelajah Pesantren Indonesia
- **Jenis Aplikasi:** Direktori pesantren Indonesia berbasis *mobile*
- **Framework:** Flutter
- **Bahasa Pemrograman:** Dart
- **Arsitektur:** Model-View-Service
- **Sumber Data:** API Pesantren Indonesia
