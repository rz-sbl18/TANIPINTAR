import 'package:flutter/material.dart';

import 'tema.dart';

/// Kunci global untuk menampilkan SnackBar dari luar BuildContext (mis. repo.dart).
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Tampilkan SnackBar saat penyimpanan/penghapusan gagal ditolak server
/// (mis. aturan keamanan atau sesi habis), sekaligus tetap mencetak ke log.
void laporGagalSimpan(String aksi, Object error) {
  debugPrint('Gagal $aksi: $error');
  final state = messengerKey.currentState;
  if (state == null) return;
  state
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('Gagal $aksi. Periksa koneksi atau coba masuk ulang.'),
        backgroundColor: Warna.bahaya,
        behavior: SnackBarBehavior.floating,
      ),
    );
}
