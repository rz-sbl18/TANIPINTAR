# TANIPINTAR

**Asisten Cerdas Usaha Tani Berbasis Data untuk Efisiensi Biaya Produksi dan Pengendalian Kehilangan Hasil Panen Padi dan Ubi Jalar**

TANIPINTAR adalah aplikasi pendamping pengelolaan usaha tani bagi petani individu, khususnya petani padi dan ubi jalar di wilayah pedesaan. Aplikasi ini membantu petani mencatat seluruh perjalanan usaha taninya — dari perencanaan tanam, pencatatan biaya, jadwal budidaya, hasil panen, penjualan, hingga evaluasi keuntungan — dalam satu sistem yang sederhana dan mudah dipahami.

> *"Dari menanam hingga mengetahui keuntungan."*

## Konsep Utama

TANIPINTAR mengintegrasikan tiga konsep:

1. **PANENPINTAR** — informasi dan pendampingan kegiatan budidaya (jadwal, kalender tanam, pengingat kegiatan)
2. **TANIHEMAT** — pengelolaan anggaran dan pengendalian biaya produksi
3. **PANENLOT** — pencatatan hasil panen, kualitas, dan pengendalian kehilangan hasil

## Fitur

- **Dashboard** — ringkasan kondisi usaha tani, cuaca lokasi, dan shortcut fitur
- **Lahan & Periode Tanam** — kelola data lahan dan buat periode tanam (satu lahan bisa punya beberapa periode)
- **Kalender Tanam** — grid kalender visual bulanan dengan jadwal kegiatan budidaya per komoditas, bisa tap tanggal untuk lihat detail
- **Pengingat Kegiatan** — notifikasi lokal untuk kegiatan budidaya yang akan datang
- **Jurnal Harian** — catatan aktivitas harian di lahan
- **Anggaran & Biaya** — catat pengeluaran (bibit, pupuk, obat, upah, dll) dan bandingkan dengan anggaran awal
- **Pencatatan Panen** — catat hasil panen berdasarkan kualitas dan kuantitas
- **Penjualan** — catat hasil yang terjual dan pendapatan
- **Laporan & Evaluasi** — ringkasan biaya, pendapatan, dan estimasi keuntungan per periode tanam
- **Kalkulator Kebutuhan** — estimasi kebutuhan benih, pupuk, dan biaya modal
- **Ekspor PDF** — cetak laporan ke PDF

## Teknologi

| Komponen | Teknologi |
|---|---|
| Framework | Flutter (`sdk: ^3.13.5`) |
| State management | Riverpod (`flutter_riverpod`) |
| Autentikasi | Firebase Authentication |
| Database | Cloud Firestore |
| Notifikasi lokal | `flutter_local_notifications` + `timezone` |
| Ekspor laporan | `pdf` + `printing` |
| API cuaca | Open-Meteo (`open-meteo.com`) |
| Platform target | Web & Android |

## Memulai Pengembangan

### Prasyarat

- Flutter SDK (channel stable, kompatibel dengan Dart `^3.13.5`)
- Project Firebase sendiri (Authentication + Cloud Firestore diaktifkan)
- Android Studio / Xcode (untuk build mobile) atau Chrome (untuk web)

### Konfigurasi Firebase (WAJIB, tidak disertakan di repo)

File konfigurasi Firebase **sengaja tidak disertakan** di repository ini karena berisi kunci rahasia project. Sebelum menjalankan aplikasi:

1. Buat project di [Firebase Console](https://console.firebase.google.com)
2. Aktifkan **Authentication** (metode Email/Password) dan **Cloud Firestore**
3. Untuk Android: unduh `google-services.json` dari Firebase Console lalu letakkan di `android/app/google-services.json`
4. Untuk iOS (jika dikembangkan): unduh `GoogleService-Info.plist` lalu letakkan di `ios/Runner/GoogleService-Info.plist`
5. Jalankan `flutterfire configure` untuk menghasilkan `lib/firebase_options.dart` sesuai project Firebase Anda sendiri

> ⚠️ File-file di atas **tidak boleh** ikut di-commit ke git. Sudah diatur di `.gitignore`.

### Instalasi & Menjalankan

```bash
flutter pub get
flutter run                 # jalankan di device/emulator Android yang terhubung
flutter run -d chrome       # jalankan di browser (Web)
```

### Build Rilis

```bash
flutter build apk --release     # build APK Android
flutter build web --release     # build Web (hasil di build/web/)
```

## Struktur Proyek

```
lib/
├── core/              # Utilitas: format angka/tanggal, perhitungan, tema warna
├── data/              # Model data & akses Firestore (repository)
├── features/          # Layar & form per fitur (lahan, biaya, panen, laporan, dst.)
├── screens/           # Layar kalender & pengingat
├── theme/             # Tema aplikasi
├── widgets/           # Komponen UI yang dipakai ulang
├── firebase_options.dart
└── main.dart
```

Dokumentasi lebih detail: lihat [`DOKUMENTASI_TEKNIS.md`](DOKUMENTASI_TEKNIS.md) dan [`PANDUAN_PENGGUNA.md`](PANDUAN_PENGGUNA.md).

## Catatan Pengembangan

- Offline-first **belum diimplementasikan** pada versi ini (diskip untuk MVP, lihat Dokumentasi Teknis)
- Target pengguna adalah petani di wilayah pedesaan dengan literasi digital beragam — prioritaskan kesederhanaan UI di atas estetika
