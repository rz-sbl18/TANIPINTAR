import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/format.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import 'form_jurnal.dart';

class LayarJurnal extends ConsumerWidget {
  final String periodeId;
  final String namaLahan;

  const LayarJurnal({
    super.key,
    required this.periodeId,
    required this.namaLahan,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jurnalAsync = ref.watch(jurnalProvider(periodeId));

    return Scaffold(
      backgroundColor: Warna.kertas,
      appBar: AppBar(
        backgroundColor: Warna.kertas,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Warna.tinta),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jurnal Kegiatan',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Warna.tinta),
            ),
            Text(
              namaLahan,
              style: const TextStyle(fontSize: 12, color: Warna.kulit2),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(context, null),
        backgroundColor: Warna.daun,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Catat Kegiatan'),
      ),
      body: jurnalAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: Warna.daun)),
        error: (e, _) => Center(child: Text('Terjadi kesalahan: $e')),
        data: (list) {
          if (list.isEmpty) return _Kosong(onTambah: () => _bukaForm(context, null));
          return _DaftarJurnal(list: list, onEdit: (j) => _bukaForm(context, j), onHapus: _hapus);
        },
      ),
    );
  }

  void _bukaForm(BuildContext context, JurnalAktivitas? edit) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FormJurnal(periodeId: periodeId, edit: edit),
      ),
    );
  }

  void _hapus(BuildContext context, JurnalAktivitas j) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('Catatan "${j.labelKegiatan}" pada ${tanggalPanjang(j.tanggal)} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal', style: TextStyle(color: Warna.kulit2)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Warna.bahaya)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await hapusJurnal(j.id);
    }
  }
}

// ── Daftar jurnal ─────────────────────────────────────────────────────────────

class _DaftarJurnal extends StatelessWidget {
  final List<JurnalAktivitas> list;
  final void Function(JurnalAktivitas) onEdit;
  final void Function(BuildContext, JurnalAktivitas) onHapus;

  const _DaftarJurnal({required this.list, required this.onEdit, required this.onHapus});

  @override
  Widget build(BuildContext context) {
    // Kelompokkan per bulan
    final Map<String, List<JurnalAktivitas>> perBulan = {};
    for (final j in list) {
      final kunci = DateFormat('MMMM yyyy', 'id').format(j.tanggal);
      perBulan.putIfAbsent(kunci, () => []).add(j);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: perBulan.entries.map((e) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 8),
              child: Text(
                e.key,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Warna.kulit2,
                ),
              ),
            ),
            ...e.value.map((j) => _KartuJurnal(
              jurnal: j,
              onEdit: () => onEdit(j),
              onHapus: () => onHapus(context, j),
            )),
          ],
        );
      }).toList(),
    );
  }
}

class _KartuJurnal extends StatelessWidget {
  final JurnalAktivitas jurnal;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  const _KartuJurnal({required this.jurnal, required this.onEdit, required this.onHapus});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Warna.kabupaten),
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ikon jenis kegiatan
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Warna.daun.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _ikonKegiatan(jurnal.jenisKegiatan),
                  size: 20,
                  color: Warna.daun,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jurnal.labelKegiatan,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Warna.tinta,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tanggalPanjang(jurnal.tanggal),
                      style: const TextStyle(fontSize: 12, color: Warna.kulit2),
                    ),
                    if (jurnal.dosis != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.science_outlined, size: 12, color: Warna.kulit2),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              jurnal.dosis!,
                              style: const TextStyle(fontSize: 12, color: Warna.kulit2),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (jurnal.catatan != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        jurnal.catatan!,
                        style: const TextStyle(fontSize: 12, color: Warna.kulit2),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // Tombol hapus
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: Warna.kulit2),
                onPressed: onHapus,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _Kosong extends StatelessWidget {
  final VoidCallback onTambah;
  const _Kosong({required this.onTambah});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.edit_note_outlined, size: 56, color: Warna.kabupaten),
            const SizedBox(height: 16),
            const Text(
              'Belum ada catatan kegiatan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Warna.tinta),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Catat setiap kegiatan di lahan agar mudah dievaluasi nanti.',
              style: TextStyle(fontSize: 13, color: Warna.kulit2),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onTambah,
              style: ElevatedButton.styleFrom(
                backgroundColor: Warna.daun,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Catat Kegiatan Pertama'),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Ikon per jenis kegiatan ───────────────────────────────────────────────────

IconData _ikonKegiatan(String jenis) {
  switch (jenis) {
    case 'pengolahan_lahan': return Icons.agriculture_outlined;
    case 'penanaman':        return Icons.grass_outlined;
    case 'pemupukan':        return Icons.eco_outlined;
    case 'penyiraman':       return Icons.water_drop_outlined;
    case 'penyiangan':       return Icons.content_cut_outlined;
    case 'penyemprotan':     return Icons.science_outlined;
    case 'pengamatan_hama':  return Icons.search_outlined;
    case 'panen':            return Icons.shopping_basket_outlined;
    default:                 return Icons.note_alt_outlined;
  }
}