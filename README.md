# 🕌 PESANTREN APP

**Pesantren App** adalah aplikasi direktori pesantren Indonesia berbasis mobile yang dikembangkan menggunakan Flutter dan bahasa pemrograman Dart. Aplikasi ini membantu pengguna mencari dan menjelajahi informasi pesantren di seluruh Indonesia berdasarkan wilayah provinsi dan kabupaten/kota melalui data yang diperoleh dari API.

Pesantren App memiliki antarmuka bertema terang (*light theme*) dengan kombinasi warna *dark teal* dan *light mint*, fitur pencarian pesantren, navigasi bertingkat dari provinsi ke kabupaten/kota hingga daftar pesantren, serta menampilkan informasi detail setiap pesantren seperti nama, NSPP, pengasuh/kyai, dan alamat.

## ✨ Fitur Utama

- **Daftar Provinsi** — Menampilkan seluruh daftar provinsi di Indonesia yang diurutkan secara alfabet A–Z.
- **Daftar Kabupaten/Kota** — Menampilkan daftar kabupaten/kota berdasarkan provinsi yang dipilih, diurutkan secara alfabet A–Z.
- **Daftar Pesantren** — Menampilkan daftar pesantren berdasarkan kabupaten/kota yang dipilih, lengkap dengan informasi detail.
- **Pencarian Provinsi** — Memudahkan pengguna menemukan provinsi berdasarkan kata kunci.
- **Pencarian Kabupaten/Kota** — Memudahkan pengguna menemukan kabupaten/kota berdasarkan kata kunci.
- **Pencarian Pesantren** — Pencarian pesantren berdasarkan nama pesantren, nama kyai/pengasuh, atau alamat.
- **Detail Pesantren** — Menampilkan informasi pesantren secara lengkap meliputi:
  - `Nama Pesantren` — Nama resmi pondok pesantren.
  - `NSPP` — Nomor Statistik Pondok Pesantren.
  - `Pengasuh/Kyai` — Nama pengasuh atau kyai pesantren.
  - `Alamat` — Alamat lengkap lokasi pesantren.
- **Navigasi Bertingkat** — Alur navigasi terstruktur dari Provinsi → Kabupaten/Kota → Pesantren.
- **Pengurutan Alfabet** — Data pada setiap halaman diurutkan berdasarkan abjad A–Z secara otomatis.
- **Status Data** — Menampilkan indikator loading serta penanganan kondisi error dan data kosong.

## 📸 Tangkapan Layar Aplikasi

### 1. Halaman Daftar Provinsi

Menampilkan seluruh daftar provinsi di Indonesia beserta kolom pencarian untuk menyaring provinsi.

<!-- Tambahkan screenshot halaman provinsi di sini -->
<!-- <img width="270" height="642" alt="Halaman Provinsi" src="URL_SCREENSHOT_PROVINSI" /> -->

### 2. Halaman Daftar Kabupaten/Kota

Menampilkan daftar kabupaten/kota berdasarkan provinsi yang dipilih beserta kolom pencarian.

<!-- Tambahkan screenshot halaman kabupaten/kota di sini -->
<!-- <img width="270" height="642" alt="Halaman Kabupaten" src="URL_SCREENSHOT_KABUPATEN" /> -->

### 3. Halaman Daftar Pesantren

Menampilkan daftar pesantren di kabupaten/kota yang dipilih, lengkap dengan informasi NSPP, pengasuh/kyai, dan alamat.

<!-- Tambahkan screenshot halaman pesantren di sini -->
<!-- <img width="270" height="642" alt="Halaman Pesantren" src="URL_SCREENSHOT_PESANTREN" /> -->

## 🛠️ Teknologi dan Package

| Teknologi / Package | Kegunaan                                                                 |
| -------------------- | ------------------------------------------------------------------------ |
| Flutter              | Framework untuk membangun aplikasi mobile.                               |
| Dart                 | Bahasa pemrograman aplikasi.                                             |
| API                  | Sumber data provinsi, kabupaten/kota, dan pesantren di Indonesia.        |
| `http`               | Mengirim permintaan HTTP untuk mengambil data dari API.                  |
| `dart:convert`       | Mengolah respons JSON menjadi data yang dapat digunakan aplikasi.        |
| Material Design 3    | Sistem desain UI modern dari Google yang digunakan pada tampilan aplikasi.|

## 🌐 Sumber Data API

Aplikasi ini menggunakan **API Pesantren Indonesia** sebagai sumber data:

| Endpoint                                          | Kegunaan                                        |
| ------------------------------------------------- | ----------------------------------------------- |
| `GET /provinsi.json`                               | Mengambil seluruh daftar provinsi di Indonesia. |
| `GET /kabupaten/{id_provinsi}.json`                | Mengambil daftar kabupaten/kota per provinsi.   |
| `GET /pesantren/{id_kabupaten}.json`               | Mengambil daftar pesantren per kabupaten/kota.  |

Base URL: `https://api-pesantren-indonesia.vercel.app`

## 📂 Struktur Proyek

Struktur file utama aplikasi Pesantren App:

```text
lib/
├── main.dart
├── models/
│   ├── provinsi.dart
│   ├── kabupaten.dart
│   └── pesantren.dart
├── services/
│   └── api_service.dart
└── views/
    ├── provinsi_page.dart
    ├── kabupaten_page.dart
    └── pesantren_page.dart

pubspec.yaml
README.md
```

Keterangan:

- `main.dart` — Titik masuk aplikasi dan konfigurasi tema (Material Design 3 dengan warna *dark teal* dan *light mint*).
- `models/provinsi.dart` — Model data provinsi dan proses pemetaan data JSON.
- `models/kabupaten.dart` — Model data kabupaten/kota dan proses pemetaan data JSON.
- `models/pesantren.dart` — Model data pesantren dan proses pemetaan data JSON (nama, NSPP, alamat, kyai).
- `services/api_service.dart` — Pengambilan dan pemrosesan data dari API Pesantren Indonesia.
- `views/provinsi_page.dart` — Halaman daftar provinsi dengan fitur pencarian.
- `views/kabupaten_page.dart` — Halaman daftar kabupaten/kota dengan fitur pencarian.
- `views/pesantren_page.dart` — Halaman daftar pesantren dengan fitur pencarian (nama, kyai, alamat).
- `pubspec.yaml` — Konfigurasi proyek dan dependensi package.

## 🏗️ Arsitektur Aplikasi

Aplikasi ini menggunakan pola arsitektur **MVC (Model-View-Controller)** sederhana:

```text
┌─────────────────────────────────────────────┐
│                   Views                      │
│  (provinsi_page, kabupaten_page,             │
│   pesantren_page)                            │
│         ↕ Menampilkan data                   │
├─────────────────────────────────────────────┤
│                  Services                    │
│  (api_service.dart)                          │
│         ↕ Mengambil & mengolah data          │
├─────────────────────────────────────────────┤
│                   Models                     │
│  (provinsi, kabupaten, pesantren)            │
│         ↕ Struktur data                      │
├─────────────────────────────────────────────┤
│                    API                       │
│  (api-pesantren-indonesia.vercel.app)        │
└─────────────────────────────────────────────┘
```

## 🚀 Cara Menjalankan Aplikasi

### 1. Persiapan

Pastikan perangkat pengembangan telah memiliki:

- Flutter SDK.
- Dart SDK yang sesuai dengan versi Flutter.
- Android Studio atau Visual Studio Code.
- Android Emulator atau perangkat Android untuk menjalankan aplikasi.
- Git, jika ingin mengkloning repositori.

### 2. Clone Repositori

Buka terminal, kemudian jalankan perintah berikut:

```bash
git clone https://github.com/renand01/Pesantren_App.git
```

Masuk ke direktori proyek:

```bash
cd Pesantren_App
```

### 3. Instal Dependensi

Jalankan perintah berikut untuk mengunduh package yang dibutuhkan:

```bash
flutter pub get
```

### 4. Periksa Konfigurasi Flutter

Pastikan instalasi Flutter telah siap:

```bash
flutter doctor
```

Selesaikan masalah konfigurasi yang dilaporkan jika diperlukan.

### 5. Jalankan Aplikasi

Hubungkan perangkat Android atau nyalakan emulator, lalu jalankan:

```bash
flutter run
```

Aplikasi Pesantren App akan dibangun dan dijalankan pada perangkat yang dipilih.

### 6. Build APK (Opsional)

Untuk membuat file APK yang dapat dipasang pada perangkat Android, jalankan:

```bash
flutter build apk --release
```

Jika proses build berhasil, file APK biasanya tersedia di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 📱 Penggunaan Aplikasi

1. Buka aplikasi **Pesantren App**.
2. Jelajahi daftar provinsi pada halaman utama.
3. Gunakan kolom pencarian untuk mencari provinsi berdasarkan kata kunci.
4. Pilih provinsi untuk melihat daftar kabupaten/kota di provinsi tersebut.
5. Gunakan kolom pencarian untuk mencari kabupaten/kota.
6. Pilih kabupaten/kota untuk melihat daftar pesantren di wilayah tersebut.
7. Gunakan kolom pencarian untuk mencari pesantren berdasarkan nama, kyai, atau alamat.
8. Lihat informasi detail pesantren meliputi nama, NSPP, pengasuh/kyai, dan alamat.

## 🎓 Informasi Proyek

- **Nama Aplikasi:** Pesantren App
- **Jenis Aplikasi:** Direktori pesantren Indonesia berbasis mobile
- **Framework:** Flutter
- **Bahasa Pemrograman:** Dart
- **Arsitektur:** MVC (Model-View-Controller)
- **Sumber Data:** API Pesantren Indonesia
