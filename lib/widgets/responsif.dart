import 'package:flutter/material.dart';

/// Titik lebar layar untuk tampilan responsif.
class Layar {
  Layar._();

  /// Mulai dari lebar ini, menu pindah dari bawah ke samping (laptop/desktop).
  static const double desktop = 900;

  /// Lebar maksimum area isi, agar baris teks dan kartu tidak terlalu panjang.
  static const double isiMaks = 1120;
}

/// Susunan kartu bergaya bento: jumlah kolom menyesuaikan lebar yang tersedia
/// dan tinggi tiap kartu mengikuti isinya.
///
/// Selama lebar kurang dari 2 kali [lebarMinKartu] (misalnya di HP), hasilnya
/// satu kolom penuh, sama seperti daftar biasa.
class GridKartu extends StatelessWidget {
  final List<Widget> children;
  final double lebarMinKartu;
  final double jarak;

  const GridKartu({
    super.key,
    required this.children,
    this.lebarMinKartu = 420,
    this.jarak = 14,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, batas) {
        final lebar = batas.maxWidth;
        var kolom = ((lebar + jarak) / (lebarMinKartu + jarak)).floor();
        if (kolom < 1) kolom = 1;
        final lebarKartu = (lebar - jarak * (kolom - 1)) / kolom;

        return Wrap(
          spacing: jarak,
          runSpacing: jarak,
          children: [
            for (final anak in children)
              SizedBox(width: lebarKartu, child: anak),
          ],
        );
      },
    );
  }
}
