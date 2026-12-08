import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import '../widgets/bentuk.dart';
import 'form_biaya.dart';

class LayarBiaya extends ConsumerWidget {
  final Periode periode;
  const LayarBiaya({super.key, required this.periode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final biayaAsync = ref.watch(biayaProvider(periode.id));
    final warna = periode.komoditas == 'ubi' ? Warna.ubi : Warna.daun;

    return biayaAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'Data biaya belum bisa dimuat.\n$e',
          style: const TextStyle(fontSize: 15, color: Warna.bahaya),
        ),
      ),
      data: (daftar) {
        final int total = daftar.fold<int>(0, (s, b) => s + b.jumlah);
        final int sisa = (periode.anggaran - total).toInt();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Kartu ringkasan anggaran ─────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Warna.kertas,
                borderRadius: BorderRadius.circular(16),
                border:
                Border.all(color: Warna.kabupaten.withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelBagian('Ringkasan Anggaran'),
                  const SizedBox(height: 10),
                  BarisStat(
                    label: 'Anggaran awal',
                    nilai: rupiah(periode.anggaran),
                  ),
                  BarisStat(
                    label: 'Total biaya',
                    nilai: rupiah(total),
                  ),
                  Divider(color: Warna.kabupaten, height: 20),
                  BarisStat(
                    label: 'Sisa anggaran',
                    nilai: rupiah(sisa),
                    bold: true,
                    negatif: sisa < 0,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ── Tombol catat biaya ───────────────────────────────
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => FormBiaya(periode: periode)),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: warna,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text(
                  'Catat biaya baru',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Daftar biaya ─────────────────────────────────────
            if (daftar.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Belum ada biaya yang dicatat untuk musim ini.',
                  style: TextStyle(fontSize: 14, color: Warna.kulit2),
                ),
              )
            else ...[
              LabelBagian('Rincian Biaya'),
              const SizedBox(height: 10),
              for (final b in daftar) ...[
                _KartuBiaya(biaya: b, warna: warna, periode: periode),
                const SizedBox(height: 8),
              ],
            ],
          ],
        );
      },
    );
  }
}

// ─── Kartu per catatan biaya ──────────────────────────────────────────────────

class _KartuBiaya extends StatelessWidget {
  final Biaya biaya;
  final Color warna;
  final Periode periode;
  const _KartuBiaya(
      {required this.biaya, required this.warna, required this.periode});

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan biaya?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text(
          'Catatan "${biaya.jenis}" sebesar ${rupiah(biaya.jumlah)} '
              'akan disembunyikan. Data tidak langsung hilang.',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Warna.bahaya),
            child: const Text('Hapus',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (yakin == true) {
      unawaited(hapusBiaya(biaya.periodeId, biaya.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final adaRincianUpah =
        biaya.upahOrang != null && biaya.upahHari != null;
    final sub = adaRincianUpah
        ? '${biaya.upahOrang} orang × ${biaya.upahHari} hari'
        : biaya.catatan;

    return Container(
      decoration: BoxDecoration(
        color: Warna.kertas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Warna.kabupaten.withValues(alpha: 0.5)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Badge jenis ────────────────────────────────────
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              biaya.jenis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: warna,
              ),
            ),
          ),
          const SizedBox(width: 10),

          // ── Info tanggal + catatan ─────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tanggalPanjang(biaya.tanggal),
                  style: const TextStyle(
                      fontSize: 13, color: Warna.kulit2),
                ),
                if (sub.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: const TextStyle(
                        fontSize: 13, color: Warna.kulit2),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  rupiah(biaya.jumlah),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Warna.tinta,
                  ),
                ),
              ],
            ),
          ),

          // ── Tombol edit & hapus ────────────────────────────
          Column(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        FormBiaya(periode: periode, biayaAwal: biaya),
                  ),
                ),
                icon: const Icon(Icons.edit_outlined,
                    size: 18, color: Warna.kulit2),
                padding: EdgeInsets.zero,
                constraints:
                const BoxConstraints(minWidth: 36, minHeight: 36),
                tooltip: 'Edit',
              ),
              IconButton(
                onPressed: () => _konfirmasiHapus(context),
                icon: const Icon(Icons.delete_outline,
                    size: 18, color: Warna.bahaya),
                padding: EdgeInsets.zero,
                constraints:
                const BoxConstraints(minWidth: 36, minHeight: 36),
                tooltip: 'Hapus',
              ),
            ],
          ),
        ],
      ),
    );
  }
}