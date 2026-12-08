import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/format.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import 'layar_pengingat.dart';

// ══════════════════════════════════════════════════════════════════════════════
// JADWAL BUDIDAYA — data referensi kegiatan per komoditas
// Hari dihitung dari tanggal tanam (hari ke-0)
// ══════════════════════════════════════════════════════════════════════════════

class _JadwalItem {
  final String kegiatan;
  final int hariMulai;
  final int? hariAkhir;
  final String keterangan;

  const _JadwalItem({
    required this.kegiatan,
    required this.hariMulai,
    this.hariAkhir,
    required this.keterangan,
  });
}

const _jadwalPadi = [
  _JadwalItem(kegiatan: 'Pengolahan lahan',    hariMulai: -14, hariAkhir: -7,  keterangan: '1–2 minggu sebelum tanam'),
  _JadwalItem(kegiatan: 'Persemaian',          hariMulai: -21, hariAkhir: -14, keterangan: '3 minggu sebelum tanam pindah'),
  _JadwalItem(kegiatan: 'Penanaman',           hariMulai: 0,                   keterangan: 'Hari tanam'),
  _JadwalItem(kegiatan: 'Pemupukan dasar',     hariMulai: 7,   hariAkhir: 10,  keterangan: 'Urea + NPK, 7–10 HST'),
  _JadwalItem(kegiatan: 'Penyiangan 1',        hariMulai: 14,  hariAkhir: 21,  keterangan: '2–3 minggu setelah tanam'),
  _JadwalItem(kegiatan: 'Pemupukan susulan 1', hariMulai: 21,  hariAkhir: 25,  keterangan: 'Urea, 21–25 HST'),
  _JadwalItem(kegiatan: 'Pengendalian hama',   hariMulai: 30,  hariAkhir: 40,  keterangan: 'Amati & semprot sesuai kondisi'),
  _JadwalItem(kegiatan: 'Pemupukan susulan 2', hariMulai: 42,  hariAkhir: 45,  keterangan: 'NPK/KCl, 42–45 HST'),
  _JadwalItem(kegiatan: 'Penyiangan 2',        hariMulai: 42,  hariAkhir: 50,  keterangan: '6–7 minggu setelah tanam'),
  _JadwalItem(kegiatan: 'Fase bunting',        hariMulai: 55,  hariAkhir: 65,  keterangan: 'Jaga pengairan, pantau blast'),
  _JadwalItem(kegiatan: 'Pengeringan lahan',   hariMulai: 100, hariAkhir: 105, keterangan: '1–2 minggu sebelum panen'),
  _JadwalItem(kegiatan: 'Panen',               hariMulai: 110, hariAkhir: 120, keterangan: '110–120 HST tergantung varietas'),
];

const _jadwalUbi = [
  _JadwalItem(kegiatan: 'Pengolahan lahan',   hariMulai: -14, hariAkhir: -7,  keterangan: 'Buat guludan 30–35 cm'),
  _JadwalItem(kegiatan: 'Penanaman stek',     hariMulai: 0,                   keterangan: 'Stek 20–30 cm, 2 ruas di bawah tanah'),
  _JadwalItem(kegiatan: 'Penyiraman awal',    hariMulai: 1,   hariAkhir: 14,  keterangan: 'Rutin hingga tanaman tumbuh kokoh'),
  _JadwalItem(kegiatan: 'Pemupukan dasar',    hariMulai: 7,   hariAkhir: 14,  keterangan: 'Urea + SP-36 + KCl'),
  _JadwalItem(kegiatan: 'Penyiangan 1',       hariMulai: 21,  hariAkhir: 28,  keterangan: '3–4 minggu setelah tanam'),
  _JadwalItem(kegiatan: 'Pemupukan susulan',  hariMulai: 30,  hariAkhir: 35,  keterangan: 'Urea + KCl, 30–35 HST'),
  _JadwalItem(kegiatan: 'Pengendalian hama',  hariMulai: 30,  hariAkhir: 60,  keterangan: 'Pantau penggerek umbi & ulat'),
  _JadwalItem(kegiatan: 'Pembalikan batang',  hariMulai: 45,  hariAkhir: 60,  keterangan: 'Cegah akar adventif'),
  _JadwalItem(kegiatan: 'Kurangi penyiraman', hariMulai: 90,  hariAkhir: 100, keterangan: 'Mendekati panen, kurangi air'),
  _JadwalItem(kegiatan: 'Panen',              hariMulai: 110, hariAkhir: 120, keterangan: '110–120 HST atau sesuai varietas'),
];

// ══════════════════════════════════════════════════════════════════════════════
// LAYAR KALENDER
// ══════════════════════════════════════════════════════════════════════════════

class LayarKalender extends ConsumerStatefulWidget {
  const LayarKalender({super.key});

  @override
  ConsumerState<LayarKalender> createState() => _LayarKalenderState();
}

class _LayarKalenderState extends ConsumerState<LayarKalender> {
  DateTime _bulanDitampilkan = DateTime(DateTime.now().year, DateTime.now().month);
  Periode? _periodeTerpilih;

  void _bulanSebelum() => setState(() =>
  _bulanDitampilkan = DateTime(_bulanDitampilkan.year, _bulanDitampilkan.month - 1));

  void _bulanBerikut() => setState(() =>
  _bulanDitampilkan = DateTime(_bulanDitampilkan.year, _bulanDitampilkan.month + 1));

  @override
  Widget build(BuildContext context) {
    final periodeAsync = ref.watch(periodeBerjalanProvider);

    return Scaffold(
      backgroundColor: Warna.kulit,
      appBar: AppBar(
        backgroundColor: Warna.kulit,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Warna.tinta),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Kalender Tanam',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Warna.tinta),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Warna.kabupaten),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LayarPengingat()),
            ),
            icon: const Icon(Icons.alarm_outlined, size: 16, color: Warna.daun),
            label: const Text('Pengingat', style: TextStyle(fontSize: 13, color: Warna.daun)),
          ),
        ],
      ),
      body: periodeAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: Warna.daun)),
        error: (e, _) => Center(child: Text('Terjadi kesalahan: $e')),
        data: (periodeList) {
          if (periodeList.isEmpty) return const _TidakAdaPeriode();

          _periodeTerpilih ??= periodeList.first;
          final periode = _periodeTerpilih!;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // Pilih periode (kalau lebih dari satu)
              if (periodeList.length > 1) ...[
                _PilihPeriode(
                  periodeList: periodeList,
                  terpilih: periode,
                  onPilih: (p) => setState(() => _periodeTerpilih = p),
                ),
                const SizedBox(height: 12),
              ],

              // Info periode aktif
              _InfoPeriode(periode: periode),
              const SizedBox(height: 16),

              // Navigasi bulan
              _NavigasiBuilan(
                bulan: _bulanDitampilkan,
                onSebelum: _bulanSebelum,
                onBerikut: _bulanBerikut,
              ),
              const SizedBox(height: 10),

              // Grid kalender
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Warna.kabupaten),
                ),
                child: _GridKalender(
                  bulan: _bulanDitampilkan,
                  periode: periode,
                ),
              ),
              const SizedBox(height: 20),

              // Daftar jadwal bulan ini
              _DaftarJadwalBulanIni(
                bulan: _bulanDitampilkan,
                periode: periode,
              ),
            ],
          );
        },
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// PILIH PERIODE
// ══════════════════════════════════════════════════════════════════════════════

class _PilihPeriode extends StatelessWidget {
  final List<Periode> periodeList;
  final Periode terpilih;
  final void Function(Periode) onPilih;

  const _PilihPeriode({required this.periodeList, required this.terpilih, required this.onPilih});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: periodeList.map((p) {
          final aktif = p.id == terpilih.id;
          return GestureDetector(
            onTap: () => onPilih(p),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: aktif ? Warna.daun : Colors.white,
                border: Border.all(color: aktif ? Warna.daun : Warna.kabupaten),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                p.lahanNama,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: aktif ? FontWeight.w600 : FontWeight.normal,
                  color: aktif ? Colors.white : Warna.tinta,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// INFO PERIODE
// ══════════════════════════════════════════════════════════════════════════════

class _InfoPeriode extends StatelessWidget {
  final Periode periode;
  const _InfoPeriode({required this.periode});

  @override
  Widget build(BuildContext context) {
    final hst = DateTime.now().difference(periode.tanggalMulai).inDays;
    final komoditas = periode.komoditas;
    final jadwal = komoditas == 'Padi' ? _jadwalPadi : _jadwalUbi;
    final estimasiPanen = periode.tanggalMulai.add(const Duration(days: 115));

    _JadwalItem? kegiatanAktif;
    for (final j in jadwal) {
      final mulai = j.hariMulai;
      final akhir = j.hariAkhir ?? j.hariMulai;
      if (hst >= mulai && hst <= akhir + 5) {
        kegiatanAktif = j;
        break;
      }
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Warna.daun.withValues(alpha: 0.07),
        border: Border.all(color: Warna.daun.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${periode.lahanNama} · $komoditas',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Warna.tinta),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tanam: ${tanggalPendek(periode.tanggalMulai)} · Hari ke-$hst',
                  style: const TextStyle(fontSize: 12, color: Warna.kulit2),
                ),
                if (kegiatanAktif != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 6, height: 6,
                        decoration: const BoxDecoration(color: Warna.daun, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Sekarang: ${kegiatanAktif.kegiatan}',
                          style: const TextStyle(fontSize: 12, color: Warna.daun, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Est. Panen', style: TextStyle(fontSize: 11, color: Warna.kulit2)),
              Text(
                tanggalPendek(estimasiPanen),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Warna.tinta),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// NAVIGASI BULAN
// ══════════════════════════════════════════════════════════════════════════════

class _NavigasiBuilan extends StatelessWidget {
  final DateTime bulan;
  final VoidCallback onSebelum;
  final VoidCallback onBerikut;

  const _NavigasiBuilan({required this.bulan, required this.onSebelum, required this.onBerikut});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left, color: Warna.tinta),
          onPressed: onSebelum,
        ),
        Text(
          DateFormat('MMMM yyyy', 'id').format(bulan),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Warna.tinta),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right, color: Warna.tinta),
          onPressed: onBerikut,
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// GRID KALENDER — dengan tap tanggal
// ══════════════════════════════════════════════════════════════════════════════

class _GridKalender extends StatelessWidget {
  final DateTime bulan;
  final Periode periode;

  const _GridKalender({required this.bulan, required this.periode});

  void _tapTanggal(BuildContext context, DateTime tgl, List<String> kegiatan) {
    if (kegiatan.isEmpty) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: Warna.kabupaten,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              tanggalPanjang(tgl),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Warna.tinta),
            ),
            const SizedBox(height: 10),
            ...kegiatan.map((k) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(color: Warna.daun, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(k, style: const TextStyle(fontSize: 14, color: Warna.tinta)),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hariAwalBuilan = DateTime(bulan.year, bulan.month, 1);
    final hariAkhirBuilan = DateTime(bulan.year, bulan.month + 1, 0);
    final offsetAwal = hariAwalBuilan.weekday % 7; // 0=Minggu
    final today = DateTime.now();

    // Hitung tanggal yang punya kegiatan
    final tanggalKegiatan = <DateTime, List<String>>{};
    final jadwal = periode.komoditas == 'Padi' ? _jadwalPadi : _jadwalUbi;
    for (final j in jadwal) {
      final mulai = periode.tanggalMulai.add(Duration(days: j.hariMulai));
      final akhir = j.hariAkhir != null
          ? periode.tanggalMulai.add(Duration(days: j.hariAkhir!))
          : mulai;
      for (var d = mulai; !d.isAfter(akhir); d = d.add(const Duration(days: 1))) {
        if (d.month == bulan.month && d.year == bulan.year) {
          tanggalKegiatan
              .putIfAbsent(DateTime(d.year, d.month, d.day), () => [])
              .add(j.kegiatan);
        }
      }
    }

    return Column(
      children: [
        // Header hari
        Row(
          children: ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'].map((h) {
            return Expanded(
              child: Center(
                child: Text(
                  h,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Warna.kulit2),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        // Grid hari
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1,
            mainAxisSpacing: 4,
            crossAxisSpacing: 2,
          ),
          itemCount: offsetAwal + hariAkhirBuilan.day,
          itemBuilder: (ctx, i) {
            if (i < offsetAwal) return const SizedBox();

            final hari = i - offsetAwal + 1;
            final tgl = DateTime(bulan.year, bulan.month, hari);
            final isToday = tgl.year == today.year &&
                tgl.month == today.month &&
                tgl.day == today.day;
            final isTanam = tgl.year == periode.tanggalMulai.year &&
                tgl.month == periode.tanggalMulai.month &&
                tgl.day == periode.tanggalMulai.day;
            final kegiatanHariIni = tanggalKegiatan[tgl] ?? [];
            final adaKegiatan = kegiatanHariIni.isNotEmpty;

            return GestureDetector(
              onTap: adaKegiatan
                  ? () => _tapTanggal(ctx, tgl, kegiatanHariIni)
                  : null,
              child: Container(
                decoration: BoxDecoration(
                  color: isTanam
                      ? Warna.hutan
                      : isToday
                      ? Warna.daun
                      : adaKegiatan
                      ? Warna.daun.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: (isToday || isTanam)
                      ? null
                      : Border.all(
                    color: adaKegiatan
                        ? Warna.daun.withValues(alpha: 0.4)
                        : Colors.transparent,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$hari',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: (isToday || isTanam) ? FontWeight.w700 : FontWeight.normal,
                        color: (isToday || isTanam) ? Colors.white : Warna.tinta,
                      ),
                    ),
                    if (adaKegiatan && !isToday && !isTanam)
                      Container(
                        width: 4, height: 4,
                        decoration: const BoxDecoration(
                          color: Warna.daun,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        // Legenda
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Legenda(warna: Warna.hutan, label: 'Tanggal tanam'),
            const SizedBox(width: 16),
            _Legenda(warna: Warna.daun, label: 'Hari ini'),
            const SizedBox(width: 16),
            _Legenda(warna: Warna.daun.withValues(alpha: 0.3), label: 'Ada kegiatan'),
          ],
        ),
      ],
    );
  }
}

class _Legenda extends StatelessWidget {
  final Color warna;
  final String label;
  const _Legenda({required this.warna, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10, height: 10,
        decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(2)),
      ),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 11, color: Warna.kulit2)),
    ],
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// DAFTAR JADWAL BULAN INI
// ══════════════════════════════════════════════════════════════════════════════

class _DaftarJadwalBulanIni extends StatelessWidget {
  final DateTime bulan;
  final Periode periode;

  const _DaftarJadwalBulanIni({required this.bulan, required this.periode});

  @override
  Widget build(BuildContext context) {
    final jadwal = periode.komoditas == 'Padi' ? _jadwalPadi : _jadwalUbi;
    final today = DateTime.now();

    final jadwalBulanIni = <({_JadwalItem item, DateTime tanggalMulai, DateTime tanggalAkhir})>[];
    for (final j in jadwal) {
      final mulai = periode.tanggalMulai.add(Duration(days: j.hariMulai));
      final akhir = j.hariAkhir != null
          ? periode.tanggalMulai.add(Duration(days: j.hariAkhir!))
          : mulai;
      if (mulai.isBefore(DateTime(bulan.year, bulan.month + 1)) &&
          akhir.isAfter(DateTime(bulan.year, bulan.month, 0))) {
        jadwalBulanIni.add((item: j, tanggalMulai: mulai, tanggalAkhir: akhir));
      }
    }

    if (jadwalBulanIni.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Warna.kabupaten),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Text(
            'Tidak ada jadwal kegiatan di bulan ini',
            style: TextStyle(fontSize: 13, color: Warna.kulit2),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jadwal Kegiatan',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Warna.tinta),
        ),
        const SizedBox(height: 10),
        ...jadwalBulanIni.map((e) {
          final sudahLewat = e.tanggalAkhir.isBefore(today);
          final sedangBerlangsung =
              !e.tanggalMulai.isAfter(today) && !e.tanggalAkhir.isBefore(today);

          final String rentangTanggal;
          if (e.tanggalMulai.day == e.tanggalAkhir.day &&
              e.tanggalMulai.month == e.tanggalAkhir.month) {
            rentangTanggal = tanggalPendek(e.tanggalMulai);
          } else {
            rentangTanggal =
            '${DateFormat('d MMM', 'id').format(e.tanggalMulai)} – ${tanggalPendek(e.tanggalAkhir)}';
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: sedangBerlangsung
                  ? Warna.daun.withValues(alpha: 0.07)
                  : sudahLewat
                  ? Warna.kabupaten.withValues(alpha: 0.15)
                  : Colors.white,
              border: Border.all(
                color: sedangBerlangsung ? Warna.daun.withValues(alpha: 0.4) : Warna.kabupaten,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: sedangBerlangsung
                        ? Warna.daun
                        : sudahLewat
                        ? Warna.kabupaten
                        : Warna.kulit,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              e.item.kegiatan,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: sudahLewat ? Warna.kulit2 : Warna.tinta,
                              ),
                            ),
                          ),
                          if (sedangBerlangsung)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Warna.daun,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Sekarang',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          if (sudahLewat)
                            const Icon(Icons.check, size: 14, color: Warna.kulit2),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rentangTanggal,
                        style: const TextStyle(fontSize: 12, color: Warna.kulit2),
                      ),
                      Text(
                        e.item.keterangan,
                        style: const TextStyle(fontSize: 11, color: Warna.kulit2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// EMPTY STATE
// ══════════════════════════════════════════════════════════════════════════════

class _TidakAdaPeriode extends StatelessWidget {
  const _TidakAdaPeriode();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_month_outlined, size: 56, color: Warna.kabupaten),
          const SizedBox(height: 16),
          const Text(
            'Belum ada periode tanam aktif',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Warna.tinta),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambahkan lahan dan mulai periode tanam untuk melihat kalender jadwal kegiatan.',
            style: TextStyle(fontSize: 13, color: Warna.kulit2),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}