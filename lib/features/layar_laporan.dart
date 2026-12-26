import 'dart:async';

import 'ekspor_pdf.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/hitung.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import '../widgets/responsif.dart';
import 'form_panen.dart';
import 'form_penjualan.dart';

class LayarLaporan extends StatefulWidget {
  const LayarLaporan({super.key});

  @override
  State<LayarLaporan> createState() => _LayarLaporanState();
}

class _LayarLaporanState extends State<LayarLaporan>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController =
  TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Warna.kulit,
          child: TabBar(
            controller: _tabController,
            labelColor: Warna.daun,
            unselectedLabelColor: Warna.redup,
            indicatorColor: Warna.daun,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700),
            tabs: const [
              Tab(text: 'Musim Berjalan'),
              Tab(text: 'Riwayat'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _DaftarPeriode(
                provider: periodeBerjalanProvider,
                pesanKosong: 'Belum ada musim tanam.',
              ),
              _DaftarPeriode(
                provider: periodeSelesaiProvider,
                pesanKosong: 'Belum ada musim yang selesai.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Daftar periode (dipakai untuk kedua tab) ────────────────────────────────

class _DaftarPeriode extends ConsumerWidget {
  const _DaftarPeriode({
    required this.provider,
    required this.pesanKosong,
  });

  final StreamProvider<List<Periode>> provider;
  final String pesanKosong;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodeAsync = ref.watch(provider);

    return periodeAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (daftarPeriode) {
        if (daftarPeriode.isEmpty) {
          return Center(
            child: Text(
              pesanKosong,
              style: TextStyle(color: Warna.redup),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GridKartu(
              lebarMinKartu: 460,
              jarak: 12,
              children: [
                for (final p in daftarPeriode) _KartuLaporan(periode: p),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _KartuLaporan extends ConsumerWidget {
  const _KartuLaporan({required this.periode});
  final Periode periode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final biayaAsync = ref.watch(biayaProvider(periode.id));
    final panenAsync = ref.watch(panenProvider(periode.id));
    final penjualanAsync = ref.watch(penjualanProvider(periode.id));

    final warna = periode.komoditas == 'padi' ? Warna.padi : Warna.ubi;
    final selesai = periode.status == 'selesai';

    return biayaAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (daftarBiaya) => panenAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const SizedBox.shrink(),
        data: (daftarPanen) => penjualanAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (daftarPenjualan) {
            final totalBiayaSudah =
            Hitung.totalBiaya(daftarBiaya.map((b) => b.jumlah));
            final totalBiayaAnggaran = periode.anggaran;
            final sisaAnggaran =
            Hitung.sisaAnggaran(totalBiayaAnggaran, totalBiayaSudah);

            final totalKarung = daftarPanen.fold<int>(
                0, (sum, p) => sum + (p.karung ?? 0));
            final bagianKarung =
            Hitung.bagianPemilikKarung(totalKarung);

            final totalUangPenjualan = totalPenjualan(daftarPenjualan);

            final bagianPemilikUbi = periode.komoditas == 'ubi'
                ? Hitung.bagianPemilikUang(
                totalUangPenjualan, totalBiayaSudah)
                : 0;

            final perkiraanUntung = periode.komoditas == 'ubi'
                ? Hitung.perkiraanUntung(
                Hitung.bagianPenggarap(
                    totalUangPenjualan, bagianPemilikUbi),
                totalBiayaSudah)
                : -totalBiayaSudah;

            final adaPanen = daftarPanen.isNotEmpty;
            final adaPenjualan = daftarPenjualan.isNotEmpty;
            final judulMusim = periode.lahanNama.isNotEmpty
                ? '${periode.labelKomoditas} · ${periode.lahanNama}'
                : periode.labelKomoditas;

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Warna.garis),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header musim ─────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.08),
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(14)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.agriculture, color: warna, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                judulMusim,
                                style: TextStyle(
                                  color: warna,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            if (selesai) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Warna.redup.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Selesai',
                                  style: TextStyle(
                                    color: Warna.redup,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            // Tombol ekspor PDF
                            GestureDetector(
                              onTap: () => eksporPdf(
                                context: context,
                                periode: periode,
                                daftarBiaya: daftarBiaya,
                                daftarPanen: daftarPanen,
                                daftarPenjualan: daftarPenjualan,
                              ),
                              child: Icon(Icons.picture_as_pdf_outlined,
                                  color: warna, size: 22),
                            ),
                          ],
                        ),
                        // ── Varietas (jika diisi) ────────────────
                        if (periode.varietas.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            periode.varietas,
                            style: TextStyle(
                              color: warna.withValues(alpha: 0.75),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── BIAYA ──
                        _judulSeksi('Ringkasan biaya'),
                        const SizedBox(height: 8),
                        _barisInfo(
                            'Anggaran awal', rupiah(totalBiayaAnggaran)),
                        _barisInfo(
                            'Total biaya tercatat', rupiah(totalBiayaSudah)),
                        _barisInfo(
                          'Sisa anggaran',
                          rupiah(sisaAnggaran),
                          warnaLabel:
                          sisaAnggaran < 0 ? Warna.bahaya : null,
                        ),
                        const SizedBox(height: 16),

                        // ── PANEN ──
                        _judulSeksi('Hasil panen'),
                        const SizedBox(height: 8),
                        if (!adaPanen) ...[
                          Text(
                            'Belum ada catatan panen.',
                            style: TextStyle(
                                color: Warna.redup, fontSize: 13),
                          ),
                          if (!selesai) ...[
                            const SizedBox(height: 8),
                            _tombolAksi(
                              context,
                              label: 'Catat panen',
                              warna: warna,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      FormPanen(periode: periode),
                                ),
                              ),
                            ),
                          ],
                        ] else ...[
                          if (periode.komoditas == 'padi') ...[
                            for (final p in daftarPanen)
                              _BarisPanen(
                                panen: p,
                                warna: warna,
                                periode: periode,
                                bisaDiubah: !selesai,
                                label: tanggalPanjang(p.tanggal),
                                nilai:
                                '${p.beratKg?.toStringAsFixed(1) ?? '-'} kg'
                                    '${(p.karung ?? 0) > 0 ? ' · ${p.karung} karung' : ''}',
                              ),
                          ] else ...[
                            for (final p in daftarPanen)
                              _BarisPanen(
                                panen: p,
                                warna: warna,
                                periode: periode,
                                bisaDiubah: !selesai,
                                label: tanggalPanjang(p.tanggal),
                                nilai:
                                '${((p.beratSuper ?? 0) + (p.beratTo ?? 0) + (p.beratOut ?? 0)).toStringAsFixed(1)} kg',
                                sub: [
                                  if ((p.beratSuper ?? 0) > 0)
                                    'Super: ${p.beratSuper?.toStringAsFixed(1)} kg',
                                  if ((p.beratTo ?? 0) > 0)
                                    'To: ${p.beratTo?.toStringAsFixed(1)} kg',
                                  if ((p.beratOut ?? 0) > 0)
                                    'Out: ${p.beratOut?.toStringAsFixed(1)} kg',
                                ],
                              ),
                          ],
                          if (!selesai) ...[
                            const SizedBox(height: 8),
                            _tombolAksi(
                              context,
                              label: 'Tambah catatan panen',
                              warna: warna,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      FormPanen(periode: periode),
                                ),
                              ),
                            ),
                          ],
                        ],
                        const SizedBox(height: 16),

                        // ── PENJUALAN ──
                        _judulSeksi('Penjualan'),
                        const SizedBox(height: 8),
                        if (!adaPenjualan) ...[
                          Text(
                            'Belum ada catatan penjualan.',
                            style: TextStyle(
                                color: Warna.redup, fontSize: 13),
                          ),
                          if (!selesai) ...[
                            const SizedBox(height: 8),
                            _tombolAksi(
                              context,
                              label: 'Catat penjualan',
                              warna: warna,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      FormPenjualan(periode: periode),
                                ),
                              ),
                            ),
                          ],
                        ] else ...[
                          for (final pj in daftarPenjualan)
                            _BarisPenjualan(
                              penjualan: pj,
                              warna: warna,
                              periode: periode,
                              bisaDiubah: !selesai,
                            ),
                          _barisInfo(
                            'Total penjualan',
                            rupiah(totalUangPenjualan),
                            tebal: true,
                          ),
                          if (!selesai) ...[
                            const SizedBox(height: 8),
                            _tombolAksi(
                              context,
                              label: 'Tambah catatan penjualan',
                              warna: warna,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      FormPenjualan(periode: periode),
                                ),
                              ),
                            ),
                          ],
                        ],
                        const SizedBox(height: 16),

                        // ── BAGIAN PEMILIK ──
                        if (adaPenjualan ||
                            (periode.komoditas == 'padi' &&
                                adaPanen)) ...[
                          _judulSeksi('Bagian pemilik lahan'),
                          const SizedBox(height: 8),
                          if (periode.komoditas == 'padi') ...[
                            Text(
                              '1 dari 3 karung',
                              style: TextStyle(
                                  color: Warna.redup, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$totalKarung karung total → ${bagianKarung.floor()} karung',
                              style: TextStyle(
                                color: warna,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ] else ...[
                            Text(
                              '1/4 dari total penjualan',
                              style: TextStyle(
                                  color: Warna.redup, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              rupiah(bagianPemilikUbi),
                              style: TextStyle(
                                color: warna,
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                        ],

                        // ── PERKIRAAN UNTUNG ──
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: perkiraanUntung >= 0
                                ? Warna.emas.withValues(alpha: 0.1)
                                : Warna.bahaya.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: perkiraanUntung >= 0
                                  ? Warna.emas.withValues(alpha: 0.4)
                                  : Warna.bahaya.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    perkiraanUntung >= 0
                                        ? Icons.trending_up
                                        : Icons.trending_down,
                                    color: perkiraanUntung >= 0
                                        ? Warna.emas
                                        : Warna.bahaya,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    selesai
                                        ? 'Hasil akhir'
                                        : 'Perkiraan untung/rugi',
                                    style: TextStyle(
                                      color: Warna.redup,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                perkiraanUntung >= 0
                                    ? rupiah(perkiraanUntung)
                                    : '− ${rupiah(perkiraanUntung.abs())}',
                                style: TextStyle(
                                  color: perkiraanUntung >= 0
                                      ? Warna.emas
                                      : Warna.bahaya,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                adaPenjualan
                                    ? 'Angka ini perkiraan berdasarkan data yang tercatat.'
                                    : 'Penjualan belum dicatat. Angka ini hanya menunjukkan total biaya yang sudah keluar.',
                                style: TextStyle(
                                  color: Warna.redup,
                                  fontSize: 11,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ── TOMBOL SELESAIKAN MUSIM ──
                        if (!selesai) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton.icon(
                              onPressed: () =>
                                  _konfirmasiSelesai(context, periode.id),
                              icon: const Icon(Icons.check_circle_outline,
                                  size: 18),
                              label: const Text('Selesaikan musim ini'),
                              style: TextButton.styleFrom(
                                foregroundColor: Warna.redup,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _konfirmasiSelesai(
      BuildContext context, String periodeId) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Selesaikan musim ini?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
          'Musim akan dipindahkan ke tab Riwayat. Anda tetap dapat melihat datanya kapan saja.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Selesaikan',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (yakin == true) {
      unawaited(selesaikanPeriode(periodeId));
    }
  }

  Widget _judulSeksi(String teks) => Text(
    teks,
    style: const TextStyle(
      color: Warna.tinta,
      fontWeight: FontWeight.w700,
      fontSize: 13,
    ),
  );

  Widget _barisInfo(String label, String nilai,
      {Color? warnaLabel, bool tebal = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: warnaLabel ?? Warna.redup,
                  fontSize: 13,
                  fontWeight: tebal ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
            Text(
              nilai,
              style: TextStyle(
                color: warnaLabel ?? Warna.tinta,
                fontSize: 13,
                fontWeight: tebal ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      );

  Widget _tombolAksi(
      BuildContext context, {
        required String label,
        required Color warna,
        required VoidCallback onTap,
      }) =>
      SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: warna),
            foregroundColor: warna,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(label,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      );
}

// ── Widget baris panen dengan tombol edit + hapus ───────────────────────────

class _BarisPanen extends StatelessWidget {
  final Panen panen;
  final Color warna;
  final Periode periode;
  final String label;
  final String nilai;
  final List<String> sub;
  final bool bisaDiubah;

  const _BarisPanen({
    required this.panen,
    required this.warna,
    required this.periode,
    required this.label,
    required this.nilai,
    this.sub = const [],
    this.bisaDiubah = true,
  });

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan panen?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
          'Catatan panen ini akan disembunyikan. Data tidak langsung hilang.',
          style: TextStyle(fontSize: 15),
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
      unawaited(hapusPanen(panen.periodeId, panen.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(
                            color: Warna.redup, fontSize: 13),
                      ),
                    ),
                    Text(
                      nilai,
                      style: const TextStyle(
                          color: Warna.tinta,
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                for (final s in sub)
                  Text(s,
                      style: const TextStyle(
                          color: Warna.redup, fontSize: 12)),
              ],
            ),
          ),
          if (bisaDiubah) ...[
            const SizedBox(width: 8),
            // Tombol edit + hapus
            Column(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          FormPanen(periode: periode, panenAwal: panen),
                    ),
                  ),
                  child: const Icon(Icons.edit_outlined,
                      size: 18, color: Warna.redup),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _konfirmasiHapus(context),
                  child: const Icon(Icons.delete_outline,
                      size: 18, color: Warna.bahaya),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Widget baris penjualan dengan tombol edit + hapus ───────────────────────

class _BarisPenjualan extends StatelessWidget {
  final Penjualan penjualan;
  final Color warna;
  final Periode periode;
  final bool bisaDiubah;

  const _BarisPenjualan({
    required this.penjualan,
    required this.warna,
    required this.periode,
    this.bisaDiubah = true,
  });

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan penjualan?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text(
          'Penjualan ${rupiah(penjualan.totalUang)} tanggal '
              '${tanggalPanjang(penjualan.tanggal)} akan disembunyikan. '
              'Data tidak langsung hilang.',
          style: const TextStyle(fontSize: 15),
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
      unawaited(hapusPenjualan(penjualan.periodeId, penjualan.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              tanggalPanjang(penjualan.tanggal),
              style: const TextStyle(color: Warna.redup, fontSize: 13),
            ),
          ),
          Text(
            rupiah(penjualan.totalUang),
            style: const TextStyle(
                color: Warna.tinta,
                fontSize: 13,
                fontWeight: FontWeight.w600),
          ),
          if (bisaDiubah) ...[
            const SizedBox(width: 8),
            // Tombol edit + hapus
            Column(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => FormPenjualan(
                          periode: periode, penjualanAwal: penjualan),
                    ),
                  ),
                  child: const Icon(Icons.edit_outlined,
                      size: 18, color: Warna.redup),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _konfirmasiHapus(context),
                  child: const Icon(Icons.delete_outline,
                      size: 18, color: Warna.bahaya),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}