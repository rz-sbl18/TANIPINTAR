import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/tema.dart';

// ════════════════════════════════════════════════
// INPUT DECORATION
// ════════════════════════════════════════════════

InputDecoration hiasInput(
    String label, {
      String? petunjuk,
      Widget? prefixIcon,
      Widget? suffixIcon,
      Color warna = Warna.daun,
    }) {
  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: c, width: w),
  );
  return InputDecoration(
    labelText: label,
    hintText: petunjuk,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    labelStyle: GoogleFonts.plusJakartaSans(
      fontSize: 14, color: Warna.kulit2,
    ),
    hintStyle: GoogleFonts.plusJakartaSans(
      fontSize: 14, color: Warna.kulit2,
    ),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    border:        border(Warna.kabupaten, 1.5),
    enabledBorder: border(Warna.kabupaten, 1.5),
    focusedBorder: border(warna, 2.5),
    errorBorder:   border(Warna.bahaya, 1.5),
  );
}

// ════════════════════════════════════════════════
// PILIHAN BESAR (toggle chip row)
// ════════════════════════════════════════════════

class PilihanBesar extends StatelessWidget {
  final List<String> label;
  final int terpilih;
  final ValueChanged<int> saatDipilih;
  final Color warna;

  const PilihanBesar({
    super.key,
    required this.label,
    required this.terpilih,
    required this.saatDipilih,
    this.warna = Warna.daun,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < label.length; i++)
          _Chip(
            label: label[i],
            aktif: i == terpilih,
            warna: warna,
            onTap: () => saatDipilih(i),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool aktif;
  final Color warna;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.aktif,
    required this.warna, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: aktif ? warna : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: aktif ? warna : Warna.kabupaten,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
            color: aktif ? Colors.white : Warna.kulit2,
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════
// LABEL BAGIAN (ALL CAPS kecil)
// ════════════════════════════════════════════════

class LabelBagian extends StatelessWidget {
  final String teks;
  final EdgeInsets padding;

  const LabelBagian(
      this.teks, {
        super.key,
        this.padding = const EdgeInsets.only(bottom: 10),
      });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(
        teks.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: Warna.kulit2,
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════
// BARIS STAT (label — nilai)
// ════════════════════════════════════════════════

class BarisStat extends StatelessWidget {
  final String label;
  final String nilai;
  final bool bold;
  final bool negatif;

  const BarisStat({
    super.key,
    required this.label,
    required this.nilai,
    this.bold = false,
    this.negatif = false,
  });

  @override
  Widget build(BuildContext context) {
    final warnaLabel = bold ? Warna.tinta : Warna.kulit2;
    final warnaNilai = negatif
        ? Warna.bahaya
        : bold
        ? Warna.tinta
        : Warna.tinta;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: bold ? 14 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: warnaLabel,
            ),
          ),
          Text(
            nilai,
            style: GoogleFonts.plusJakartaSans(
              fontSize: bold ? 14 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: warnaNilai,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════
// KARTU MUSIM
// ════════════════════════════════════════════════

class KartuMusim extends StatelessWidget {
  final String namaTanaman;
  final String namaLahan;
  final String tanggalMulai;
  final int sisaAnggaran;
  final int anggaranAwal;
  final bool sewa;
  final VoidCallback onLihat;
  final VoidCallback onCatat;

  const KartuMusim({
    super.key,
    required this.namaTanaman,
    required this.namaLahan,
    required this.tanggalMulai,
    required this.sisaAnggaran,
    required this.anggaranAwal,
    required this.sewa,
    required this.onLihat,
    required this.onCatat,
  });

  bool get _isPadi => !namaTanaman.toLowerCase().contains('ubi');
  Color get _aksen => _isPadi ? Warna.daun : Warna.ubi;

  String _fmt(int n) => 'Rp${n.toString()
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

  @override
  Widget build(BuildContext context) {
    final pct = anggaranAwal > 0
        ? (1 - sisaAnggaran / anggaranAwal).clamp(0.0, 1.0)
        : 0.0;

    // Deteksi warna background card dari theme untuk menentukan
    // apakah teks harus terang atau gelap
    final cardColor = Theme.of(context).cardTheme.color
        ?? Theme.of(context).colorScheme.surface;
    final isDarkCard = cardColor.computeLuminance() < 0.15;

    final warnaTeksUtama = isDarkCard ? Colors.white : Warna.tinta;
    final warnaTeksSekunder = isDarkCard
        ? Colors.white.withValues(alpha: 0.65)
        : Warna.kulit2;
    final warnaLabel = isDarkCard
        ? Colors.white.withValues(alpha: 0.55)
        : Warna.kulit2;
    final warnaProgressBg = isDarkCard
        ? Colors.white.withValues(alpha: 0.15)
        : Warna.kertas;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$namaTanaman  $namaLahan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15, fontWeight: FontWeight.w700,
                          letterSpacing: -0.3, color: _aksen,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Mulai $tanggalMulai · ${sewa ? "Sewa" : "Milik sendiri"}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11, color: warnaTeksSekunder,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'SISA ANGGARAN',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9, fontWeight: FontWeight.w700,
                        letterSpacing: 0.6, color: warnaLabel,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _fmt(sisaAnggaran),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15, fontWeight: FontWeight.w800,
                        letterSpacing: -0.4, color: warnaTeksUtama,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ── Progress bar ──
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 4,
                backgroundColor: warnaProgressBg,
                valueColor: AlwaysStoppedAnimation(_aksen),
              ),
            ),

            const SizedBox(height: 14),

            // ── Tombol ──
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onLihat,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _aksen,
                      side: BorderSide(color: _aksen, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: const Text('Lihat biaya'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onCatat,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _aksen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: const Text('Catat biaya'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════
// BLOK CATAT (layar Catat)
// ════════════════════════════════════════════════

class BlokCatat extends StatelessWidget {
  final String namaTanaman;
  final String namaLahan;
  final int sisaAnggaran;
  final VoidCallback onBiaya;
  final VoidCallback onPanen;

  const BlokCatat({
    super.key,
    required this.namaTanaman,
    required this.namaLahan,
    required this.sisaAnggaran,
    required this.onBiaya,
    required this.onPanen,
  });

  bool get _isPadi => !namaTanaman.toLowerCase().contains('ubi');
  Color get _aksen => _isPadi ? Warna.daun : Warna.ubi;

  String _fmt(int n) => 'Rp${n.toString()
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardTheme.color
        ?? Theme.of(context).colorScheme.surface;
    final isDarkCard = cardColor.computeLuminance() < 0.15;

    final warnaTeksUtama = isDarkCard ? Colors.white : Warna.tinta;
    final warnaTeksSekunder = isDarkCard
        ? Colors.white.withValues(alpha: 0.60)
        : Warna.kulit2;
    final warnaDivider = isDarkCard
        ? Colors.white.withValues(alpha: 0.08)
        : Warna.tinta.withValues(alpha: 0.08);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(
                    color: _aksen,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$namaTanaman  $namaLahan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14, fontWeight: FontWeight.w700,
                      color: warnaTeksUtama,
                    ),
                  ),
                ),
                Text(
                  '${_fmt(sisaAnggaran)} sisa',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11, color: warnaTeksSekunder,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),

          // Divider
          Divider(height: 1, color: warnaDivider),

          // Tombol aksi
          IntrinsicHeight(
            child: Row(
              children: [
                _AksiBtn(
                  ikon: Icons.payments_outlined,
                  label: 'Catat Biaya',
                  warna: warnaTeksSekunder,
                  bg: isDarkCard
                      ? Colors.white.withValues(alpha: 0.06)
                      : Warna.kulit,
                  onTap: onBiaya,
                ),
                VerticalDivider(
                  width: 1,
                  color: warnaDivider,
                ),
                _AksiBtn(
                  ikon: _isPadi
                      ? Icons.grass_rounded
                      : Icons.spa_rounded,
                  label: 'Catat Panen',
                  warna: Colors.white,
                  bg: _aksen,
                  onTap: onPanen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AksiBtn extends StatelessWidget {
  final IconData ikon;
  final String label;
  final Color warna;
  final Color bg;
  final VoidCallback onTap;

  const _AksiBtn({
    required this.ikon, required this.label,
    required this.warna, required this.bg, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: bg,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(ikon, size: 22, color: warna),
              const SizedBox(height: 5),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11, fontWeight: FontWeight.w600,
                  color: warna, letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}