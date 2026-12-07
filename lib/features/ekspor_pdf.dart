import 'package:flutter/material.dart' show BuildContext;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/format.dart';
import '../core/hitung.dart';
import '../data/model.dart';

/// Dipanggil dari layar laporan. Membuka dialog share/print PDF.
Future<void> eksporPdf({
  required BuildContext context,
  required Periode periode,
  required List<Biaya> daftarBiaya,
  required List<Panen> daftarPanen,
  required List<Penjualan> daftarPenjualan,
}) async {
  final doc = pw.Document();

  // ── Hitung ringkasan ───────────────────────────────────────────
  final totalBiaya = Hitung.totalBiaya(daftarBiaya.map((b) => b.jumlah));
  final sisaAnggaran = Hitung.sisaAnggaran(periode.anggaran, totalBiaya);
  final totalKarung =
  daftarPanen.fold<int>(0, (s, p) => s + (p.karung ?? 0));
  final bagianKarung = Hitung.bagianPemilikKarung(totalKarung);
  final totalPenjualanUang =
  daftarPenjualan.fold<int>(0, (s, pj) => s + pj.totalUang);
  final bagianPemilikUbi = periode.komoditas == 'ubi'
      ? Hitung.bagianPemilikUang(totalPenjualanUang, totalBiaya)
      : 0;
  final perkiraanUntung = periode.komoditas == 'ubi'
      ? Hitung.perkiraanUntung(
      Hitung.bagianPenggarap(totalPenjualanUang, bagianPemilikUbi),
      totalBiaya)
      : -totalBiaya;

  // ── Warna tema komoditas ───────────────────────────────────────
  final warnaPdf = periode.komoditas == 'padi'
      ? const PdfColor.fromInt(0xFF1E6B45)
      : const PdfColor.fromInt(0xFFB4531A);

  // ── Style teks ────────────────────────────────────────────────
  final styleJudul = pw.TextStyle(
      fontSize: 18, fontWeight: pw.FontWeight.bold, color: warnaPdf);
  final styleSubjudul = pw.TextStyle(
      fontSize: 13, fontWeight: pw.FontWeight.bold, color: warnaPdf);
  final styleLabel =
  pw.TextStyle(fontSize: 11, color: const PdfColor.fromInt(0xFF4F5F55));
  final styleNilai = pw.TextStyle(
      fontSize: 11, fontWeight: pw.FontWeight.bold,
      color: const PdfColor.fromInt(0xFF14231A));
  final styleKecil =
  pw.TextStyle(fontSize: 10, color: const PdfColor.fromInt(0xFF4F5F55));

  // ── Helper widgets ────────────────────────────────────────────
  pw.Widget barisInfo(String label, String nilai, {bool tebal = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label,
                style: tebal
                    ? pw.TextStyle(
                    fontSize: 11, fontWeight: pw.FontWeight.bold)
                    : styleLabel),
            pw.Text(nilai,
                style: tebal
                    ? pw.TextStyle(
                    fontSize: 11, fontWeight: pw.FontWeight.bold)
                    : styleNilai),
          ],
        ),
      );

  pw.Widget garis() => pw.Divider(
      color: const PdfColor.fromInt(0xFFD5DBD5), thickness: 0.5);

  pw.Widget judulSeksi(String teks) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
    child: pw.Text(teks, style: styleSubjudul),
  );

  // ── Susun halaman PDF ─────────────────────────────────────────
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      header: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('TANIPINTAR  Laporan Usaha Tani', style: styleJudul),
          pw.SizedBox(height: 4),
          pw.Text(
            '${periode.labelKomoditas} · ${periode.lahanNama} · '
                'Mulai ${tanggalPanjang(periode.tanggalMulai)}',
            style: styleKecil,
          ),
          pw.SizedBox(height: 8),
          pw.Divider(color: warnaPdf, thickness: 1.5),
        ],
      ),
      footer: (ctx) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Dicetak dari TANIPINTAR', style: styleKecil),
          pw.Text('Halaman ${ctx.pageNumber} / ${ctx.pagesCount}',
              style: styleKecil),
        ],
      ),
      build: (ctx) => [
        // ── Ringkasan biaya ──────────────────────────────────────
        judulSeksi('Ringkasan Biaya'),
        barisInfo('Anggaran awal', rupiah(periode.anggaran)),
        barisInfo('Total biaya tercatat', rupiah(totalBiaya)),
        barisInfo(
          sisaAnggaran >= 0 ? 'Sisa anggaran' : 'Biaya melebihi anggaran',
          rupiah(sisaAnggaran.abs()),
          tebal: true,
        ),

        // ── Daftar biaya ─────────────────────────────────────────
        if (daftarBiaya.isNotEmpty) ...[
          judulSeksi('Rincian Biaya'),
          garis(),
          ...daftarBiaya.map((b) {
            final sub = b.upahOrang != null
                ? '${b.upahOrang} orang × ${b.upahHari} hari'
                : b.catatan;
            return pw.Column(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 3),
                  child: pw.Row(
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: pw.BoxDecoration(
                          color: warnaPdf.shade(0.85),
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.Text(b.jenis,
                            style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold,
                                color: warnaPdf)),
                      ),
                      pw.SizedBox(width: 8),
                      pw.Expanded(
                        child: pw.Text(tanggalPanjang(b.tanggal),
                            style: styleKecil),
                      ),
                      pw.Text(rupiah(b.jumlah), style: styleNilai),
                    ],
                  ),
                ),
                if (sub.isNotEmpty)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
                    child: pw.Align(
                      alignment: pw.Alignment.centerLeft,
                      child: pw.Text(sub, style: styleKecil),
                    ),
                  ),
                garis(),
              ],
            );
          }),
        ],

        // ── Hasil panen ──────────────────────────────────────────
        judulSeksi('Hasil Panen'),
        if (daftarPanen.isEmpty)
          pw.Text('Belum ada catatan panen.', style: styleKecil)
        else if (periode.komoditas == 'padi') ...[
          garis(),
          ...daftarPanen.map((p) => pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 3),
            child: pw.Column(
              children: [
                barisInfo(
                  tanggalPanjang(p.tanggal),
                  '${p.beratKg?.toStringAsFixed(1) ?? '-'} kg'
                      '${(p.karung ?? 0) > 0 ? ' · ${p.karung} karung' : ''}',
                ),
                garis(),
              ],
            ),
          )),
          if (totalKarung > 0)
            barisInfo(
              'Bagian pemilik lahan (1/3 karung)',
              '${bagianKarung.floor()} karung dari $totalKarung karung',
              tebal: true,
            ),
        ] else ...[
          garis(),
          ...daftarPanen.map((p) {
            final total = (p.beratSuper ?? 0) +
                (p.beratTo ?? 0) +
                (p.beratOut ?? 0);
            return pw.Column(
              children: [
                barisInfo(tanggalPanjang(p.tanggal),
                    '${total.toStringAsFixed(1)} kg total'),
                if ((p.beratSuper ?? 0) > 0)
                  barisInfo('  Grade Super',
                      '${p.beratSuper?.toStringAsFixed(1)} kg'),
                if ((p.beratTo ?? 0) > 0)
                  barisInfo(
                      '  Grade To', '${p.beratTo?.toStringAsFixed(1)} kg'),
                if ((p.beratOut ?? 0) > 0)
                  barisInfo('  Grade Out (di lahan)',
                      '${p.beratOut?.toStringAsFixed(1)} kg'),
                garis(),
              ],
            );
          }),
        ],

        // ── Penjualan ────────────────────────────────────────────
        judulSeksi('Penjualan'),
        if (daftarPenjualan.isEmpty)
          pw.Text('Belum ada catatan penjualan.', style: styleKecil)
        else ...[
          garis(),
          ...daftarPenjualan.map((pj) => pw.Column(
            children: [
              barisInfo(
                  tanggalPanjang(pj.tanggal), rupiah(pj.totalUang)),
              if (pj.catatan.isNotEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
                  child: pw.Align(
                    alignment: pw.Alignment.centerLeft,
                    child: pw.Text(pj.catatan, style: styleKecil),
                  ),
                ),
              garis(),
            ],
          )),
          barisInfo('Total penjualan', rupiah(totalPenjualanUang),
              tebal: true),
          if (periode.komoditas == 'ubi')
            barisInfo(
                'Bagian pemilik lahan (1/4)', rupiah(bagianPemilikUbi)),
        ],

        // ── Perkiraan untung/rugi ─────────────────────────────────
        pw.SizedBox(height: 14),
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: perkiraanUntung >= 0
                ? const PdfColor.fromInt(0xFFFFF8E1)
                : const PdfColor.fromInt(0xFFFFEBEE),
            border: pw.Border(
              left: pw.BorderSide(
                color: perkiraanUntung >= 0
                    ? const PdfColor.fromInt(0xFFF0B429)
                    : const PdfColor.fromInt(0xFFA63A12),
                width: 3,
              ),
            ),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Perkiraan Untung / Rugi',
                  style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: perkiraanUntung >= 0
                          ? const PdfColor.fromInt(0xFFF0B429)
                          : const PdfColor.fromInt(0xFFA63A12))),
              pw.SizedBox(height: 4),
              pw.Text(
                perkiraanUntung >= 0
                    ? rupiah(perkiraanUntung)
                    : '− ${rupiah(perkiraanUntung.abs())}',
                style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: perkiraanUntung >= 0
                        ? const PdfColor.fromInt(0xFFF0B429)
                        : const PdfColor.fromInt(0xFFA63A12)),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                daftarPenjualan.isNotEmpty
                    ? 'Angka ini perkiraan berdasarkan data yang tercatat.'
                    : 'Penjualan belum dicatat. Angka ini hanya menunjukkan total biaya.',
                style: styleKecil,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // ── Tampilkan dialog share/print/simpan ───────────────────────
  final bytes = await doc.save();
  await Printing.sharePdf(
    bytes: bytes,
    filename:
    'TANIPINTAR_${periode.labelKomoditas}_${periode.lahanNama}_${periode.namaMusim}'
        .replaceAll(' ', '_') + '.pdf',
  );
}