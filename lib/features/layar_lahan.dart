import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import '../widgets/bentuk.dart';
import '../widgets/responsif.dart';
import 'form_lahan.dart';
import 'form_periode.dart';

class LayarLahan extends ConsumerWidget {
  const LayarLahan({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lahan = ref.watch(lahanProvider);

    return lahan.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'Data lahan belum bisa dimuat.\n$e',
          style: const TextStyle(fontSize: 15, color: Warna.bahaya),
        ),
      ),
      data: (daftar) => ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ── Tombol tambah lahan ──────────────────────────────
          // Di layar lebar tombol tidak dibuat selebar layar.
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SizedBox(
                height: 50,
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FormLahan()),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: const Text('Tambah Lahan',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Label section ────────────────────────────────────
          if (daftar.isNotEmpty) LabelBagian('Daftar Lahan'),
          if (daftar.isNotEmpty) const SizedBox(height: 12),

          // ── Kosong ──────────────────────────────────────────
          if (daftar.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Belum ada lahan. Tekan "Tambah Lahan" untuk mencatat sawah atau ladang Bapak/Ibu.',
                style: TextStyle(fontSize: 15, color: Warna.kulit2),
              ),
            ),

          // ── Kartu lahan ──────────────────────────────────────
          GridKartu(
            lebarMinKartu: 400,
            jarak: 12,
            children: [
              for (final l in daftar) _KartuLahan(lahan: l),
            ],
          ),
        ],
      ),
    );
  }
}

class _KartuLahan extends ConsumerWidget {
  final Lahan lahan;
  const _KartuLahan({required this.lahan});

  Future<void> _konfirmasiHapus(
      BuildContext context, List<Periode> musimBerjalan) async {
    if (musimBerjalan.isNotEmpty) {
      final daftarMusim =
          musimBerjalan.map((p) => p.labelKomoditas).join(', ');
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Tidak bisa menghapus lahan',
              style: TextStyle(fontWeight: FontWeight.w700)),
          content: Text(
            'Lahan "${lahan.nama}" masih memiliki musim yang sedang berjalan ($daftarMusim). '
            'Selesaikan musim tersebut terlebih dahulu sebelum menghapus lahan.',
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Mengerti',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
      return;
    }

    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus lahan?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text(
          'Lahan "${lahan.nama}" akan disembunyikan. Riwayat musim yang sudah selesai tetap tersimpan di Laporan.',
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
    if (yakin == true) unawaited(hapusLahan(lahan.id));
  }

  Future<void> _konfirmasiSelesai(
      BuildContext context, Periode periode) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Selesaikan musim?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text(
          'Musim "${periode.labelKomoditas}  ${periode.lahanNama}" akan ditandai selesai. '
              'Data tetap tersimpan dan bisa dilihat di Laporan.',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Warna.daun),
            child: const Text('Selesaikan',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (yakin == true) unawaited(selesaikanPeriode(periode.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodeAsync = ref.watch(periodeBerjalanProvider);
    final musimLahan = periodeAsync.maybeWhen(
      data: (daftar) =>
          daftar.where((p) => p.lahanId == lahan.id).toList(),
      orElse: () => <Periode>[],
    );

    final bool adaMusim = musimLahan.isNotEmpty;
    final bool sewa = lahan.labelPenguasaan.toLowerCase().contains('sewa');

    return Container(
      decoration: BoxDecoration(
        color: Warna.kertas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Warna.kabupaten.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Baris atas: info + aksi ──────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nama + badge sewa/milik
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              lahan.nama,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Warna.tinta,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: sewa
                                  ? Warna.emas.withValues(alpha: 0.12)
                                  : Warna.daun.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              sewa ? 'SEWA' : 'MILIK',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: sewa ? Warna.emas : Warna.daun,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        lahan.luasTeks,
                        style: const TextStyle(
                            fontSize: 13, color: Warna.kulit2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Edit + Hapus icon
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FormLahan(lahanAwal: lahan),
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined,
                          size: 18, color: Warna.kulit2),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                          minWidth: 36, minHeight: 36),
                      tooltip: 'Edit lahan',
                    ),
                    IconButton(
                      onPressed: () => _konfirmasiHapus(context, musimLahan),
                      icon: const Icon(Icons.delete_outline,
                          size: 18, color: Warna.bahaya),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                          minWidth: 36, minHeight: 36),
                      tooltip: 'Hapus lahan',
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(color: Warna.kabupaten, height: 1),
            const SizedBox(height: 12),

            // ── Baris bawah: musim berjalan + tombol ─────────
            if (!adaMusim)
            // Belum ada musim — tampilkan tombol mulai
              SizedBox(
                width: double.infinity,
                height: 42,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => FormPeriode(lahan: lahan)),
                  ),
                  icon: const Icon(Icons.eco_outlined, size: 16),
                  label: const Text('Mulai Musim',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Warna.daun,
                    side: const BorderSide(color: Warna.daun, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              )
            else
            // Ada musim berjalan
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final p in musimLahan)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          // Dot warna komoditas
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(right: 8, top: 1),
                            decoration: BoxDecoration(
                              color: p.komoditas == 'ubi'
                                  ? Warna.ubi
                                  : Warna.daun,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${p.labelKomoditas} · mulai ${tanggalPendek(p.tanggalMulai)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: p.komoditas == 'ubi'
                                    ? Warna.ubi
                                    : Warna.daun,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 34,
                            child: OutlinedButton(
                              onPressed: () =>
                                  _konfirmasiSelesai(context, p),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Warna.kulit2,
                                side: BorderSide(
                                    color: Warna.kabupaten, width: 1),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(8)),
                              ),
                              child: const Text('Selesaikan',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Tombol tambah musim baru (di bawah musim aktif)
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => FormPeriode(lahan: lahan)),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 15),
                      label: const Text('Mulai musim baru',
                          style: TextStyle(fontSize: 13)),
                      style: TextButton.styleFrom(
                        foregroundColor: Warna.kulit2,
                      ),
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

