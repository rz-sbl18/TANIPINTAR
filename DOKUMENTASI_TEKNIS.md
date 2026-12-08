# Dokumentasi Teknis — TANIPINTAR

Dokumen ini menjelaskan arsitektur, struktur data, dan logika perhitungan aplikasi TANIPINTAR, ditulis berdasarkan kode sumber yang ada di repository ini.

## 1. Arsitektur

TANIPINTAR dibangun dengan Flutter, menargetkan Web dan Android dari satu basis kode.

```
┌─────────────────────┐
│   UI (features/,    │  ← Layar & form, dibangun dengan ConsumerWidget/ConsumerStatefulWidget
│   screens/, widgets/)│
└──────────┬───────────┘
           │ watch/read provider
┌──────────▼───────────┐
│  State (Riverpod)     │  ← StreamProvider yang membungkus query Firestore
│  lib/data/repo.dart   │
└──────────┬───────────┘
           │ CRUD
┌──────────▼───────────┐
│  Cloud Firestore      │  ← Database utama, per-user (lihat struktur di bawah)
└──────────┬───────────┘
           │
┌──────────▼───────────┐
│  Firebase Auth        │  ← Autentikasi Email/Password
└───────────────────────┘
```

Pemisahan tanggung jawab:
- **`lib/data/model.dart`** — definisi model data murni (Lahan, Periode, Biaya, Panen, Penjualan, Pengingat, JurnalAktivitas) + konversi ke/dari dokumen Firestore
- **`lib/data/repo.dart`** — satu-satunya tempat yang berbicara langsung ke Firestore (query, create, update, soft-delete), diekspos sebagai Riverpod provider
- **`lib/core/hitung.dart`** — semua rumus uang & hasil panen terpusat di satu tempat (lihat §4)
- **`lib/core/format.dart`** — format tampilan (tanggal, angka, Rupiah)
- **`lib/features/`, `lib/screens/`** — layar per fitur, hanya memanggil provider dan menampilkan data

## 2. Struktur Data Firestore

Semua data disimpan per pengguna di bawah `users/{uid}/`, sehingga data satu petani tidak pernah bercampur dengan petani lain.

```
users/{uid}/
├── lahan/{lahanId}
│     nama, luasBata, penguasaan, terhapus, dibuat
│
├── periode/{periodeId}
│     lahanId, lahanNama, komoditas, varietas,
│     tanggalMulai, anggaran, status, terhapus, dibuat
│   │
│   ├── biaya/{biayaId}          (subkoleksi di dalam periode)
│   │     periodeId, jenis, jumlah, tanggal, catatan,
│   │     upahOrang, upahHari, upahSehari (opsional), terhapus, dibuat
│   │
│   ├── panen/{panenId}          (subkoleksi di dalam periode)
│   │     periodeId, komoditas, tanggal, catatan,
│   │     beratKg, karung, beratSuper, beratTo, beratOut (sesuai komoditas)
│   │
│   └── penjualan/{penjualanId}  (subkoleksi di dalam periode)
│         periodeId, komoditas, tanggal, totalUang, catatan
│
├── jurnal/{jurnalId}
│     periodeId, tanggal, jenisKegiatan, labelKegiatan, dosis, catatan, terhapus
│
└── pengingat/{pengingatId}
      kegiatan, tanggal, namaLahan, catatan, notifId, terhapus, dibuat
```

**Soft delete:** sebagian besar koleksi (`lahan`, `periode`, `biaya`, `panen`, `penjualan`, `pengingat`, `jurnal`) menggunakan field `terhapus: bool` alih-alih benar-benar menghapus dokumen. Query daftar selalu memfilter `terhapus == false`.

**Status periode:** field `status` pada `periode` bernilai `'berjalan'` untuk musim aktif. Provider `periodeBerjalanProvider` memfilter berdasarkan nilai ini — bukan `'aktif'` (ini pernah jadi sumber bug kalender putih, lihat Riwayat Perbaikan di §6).

## 3. State Management (Riverpod)

Semua data dibaca melalui `StreamProvider` yang membungkus `.snapshots()` Firestore, sehingga UI otomatis update saat data berubah (real-time).

Catatan penting dari riwayat pengembangan: provider yang membungkus koleksi yang perlu tetap hidup lintas-navigasi (misalnya pengingat) **tidak boleh** memakai `.autoDispose`, karena Firestore stream akan di-cancel setiap widget rebuild, menyebabkan data berkedip-kedip.

## 4. Rumus Perhitungan (`lib/core/hitung.dart`)

Semua rumus uang terpusat di class `Hitung` agar tidak terjadi duplikasi logika dan hasil tidak berbeda antar layar.

| Rumus | Keterangan |
|---|---|
| `luasM2 = bata × 14` | Konversi satuan luas lahan (1 bata = 14 m²) |
| `upah = orang × hari × upahSehari` | Perhitungan biaya tenaga kerja |
| `totalBiaya = Σ semua biaya` | Penjumlahan seluruh transaksi biaya dalam satu periode |
| `sisaAnggaran = anggaran − totalBiaya` | Perbandingan anggaran vs realisasi |
| `bagianPemilikKarung (padi, sewa/bagi hasil)` | Pemilik lahan mendapat 1 dari 3 karung gabah basah (`1/3`, bisa pecahan) |
| `bagianPemilikUang (ubi, sewa/bagi hasil)` | Pemilik mendapat 1/4 dari hasil jual **setelah** potongan bandar. Jika hasil bersih (jual − biaya) ≤ 0, bagian pemilik = 0 |
| `bagianPenggarap = hasilJual − bagianPemilik` | Sisa untuk penggarap |
| `perkiraanUntung = bagianPenggarap − totalBiaya` | Estimasi untung penggarap (penggarap menanggung biaya) |
| `perkiraanUntungPendapatan = totalPendapatan − totalBiaya` | Rumus umum: Keuntungan = Pendapatan − Total Biaya |

> Semua hasil keuntungan **ditampilkan sebagai estimasi**, bukan angka final — sesuai arahan awal proyek bahwa keuntungan bergantung sepenuhnya pada data yang dimasukkan pengguna. Biaya yang belum dicatat tidak ikut terhitung.

## 5. Jadwal Budidaya & Kalender (`lib/screens/layar_kalender.dart`)

Jadwal kegiatan budidaya (pengolahan lahan, pemupukan, penyiangan, dst.) disimpan sebagai data referensi statis di kode (`_jadwalPadi`, `_jadwalUbi`), dihitung relatif terhadap **hari tanam (hari ke-0)** dari setiap periode. Kalender grid bulanan menandai:
- Tanggal tanam (`Warna.hutan`)
- Hari ini (`Warna.daun`)
- Tanggal yang punya kegiatan terjadwal (titik hijau, bisa di-tap untuk lihat detail)

Jadwal ini adalah **estimasi umum** berdasarkan rata-rata varietas unggul 110–120 HST (Hari Setelah Tanam) — bukan rekomendasi dosis pupuk/pestisida spesifik, sesuai batasan di spesifikasi awal proyek.

## 6. Riwayat Perbaikan Teknis Penting

Dicatat agar tidak terulang di pengembangan selanjutnya:

| Masalah | Penyebab | Perbaikan |
|---|---|---|
| Kalender tampil putih kosong | Filter periode memakai `status == 'aktif'`, padahal Firestore menyimpan `'berjalan'` | Filter disamakan jadi `'berjalan'` |
| Pengingat kedip-kedip | `StreamProvider.autoDispose` membatalkan langganan Firestore setiap rebuild | Diganti ke `StreamProvider` biasa (non-autoDispose) |
| Data jurnal/pengingat hilang saat restart app | UID diambil dari stream auth (asinkron, belum siap saat widget pertama dibangun) | Diganti ke `FirebaseAuth.instance.currentUser?.uid` (sinkron) |
| Kalkulator duplikat di tab Catat & Beranda | Shortcut yang sama sengaja dipasang di dua tempat | Dihapus dari tab Catat, tetap di Beranda |
| Grid kalender visual tidak muncul | Widget grid sudah dibuat tapi tidak dipasang ke `build()` layar kalender | Dipasang + ditambah fungsi tap-tanggal |
| `google-services.json` ter-commit ke git | Belum ada rule di `.gitignore` saat commit pertama | Dihapus dari tracking + histori git ditulis ulang + ditambahkan ke `.gitignore` |

## 7. Keamanan

- `google-services.json` dan `GoogleService-Info.plist` **tidak boleh** masuk git — sudah di `.gitignore`
- Setiap query Firestore di `repo.dart` selalu di-scope ke `users/{currentUser.uid}` — satu pengguna tidak bisa mengakses data pengguna lain selama Firestore Security Rules dikonfigurasi untuk menegakkan hal ini (periksa `firebase.json` dan rules Firestore di Firebase Console; rules tidak disertakan dalam audit dokumen ini karena tidak ditemukan sebagai file terpisah di repo saat dokumen ini ditulis — **perlu diverifikasi langsung di Firebase Console**)

## 8. Keterbatasan yang Diketahui (per penulisan dokumen ini)

- **Offline-first belum diimplementasikan.** Aplikasi mengandalkan koneksi internet aktif untuk membaca/menulis data ke Firestore. Ini adalah keputusan sadar untuk MVP (lihat opsi bertahap di spesifikasi awal proyek), bukan sesuatu yang terlewat.
- Jadwal budidaya bersifat estimasi umum per komoditas, tidak disesuaikan otomatis dengan varietas spesifik atau kondisi cuaca aktual.
