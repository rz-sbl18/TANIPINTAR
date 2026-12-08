import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';

// Daftar jenis kegiatan beserta label tampilan
const _daftarKegiatan = [
  {'kode': 'pengolahan_lahan',  'label': 'Pengolahan lahan'},
  {'kode': 'penanaman',         'label': 'Penanaman'},
  {'kode': 'pemupukan',         'label': 'Pemupukan'},
  {'kode': 'penyiraman',        'label': 'Penyiraman'},
  {'kode': 'penyiangan',        'label': 'Penyiangan'},
  {'kode': 'penyemprotan',      'label': 'Penyemprotan pestisida'},
  {'kode': 'pengamatan_hama',   'label': 'Pengamatan hama & penyakit'},
  {'kode': 'panen',             'label': 'Panen'},
  {'kode': 'lainnya',           'label': 'Lainnya…'},
];

// Jenis yang menampilkan field Dosis
const _jenisDenganDosis = {'pemupukan', 'penyemprotan'};

class FormJurnal extends ConsumerStatefulWidget {
  final String periodeId;
  final JurnalAktivitas? edit; // null = tambah baru

  const FormJurnal({super.key, required this.periodeId, this.edit});

  @override
  ConsumerState<FormJurnal> createState() => _FormJurnalState();
}

class _FormJurnalState extends ConsumerState<FormJurnal> {
  final _formKey = GlobalKey<FormState>();

  late DateTime _tanggal;
  String _jenisKegiatan = 'pengolahan_lahan';
  final _labelLainCtrl = TextEditingController();
  final _dosisCtrl     = TextEditingController();
  final _catatanCtrl   = TextEditingController();

  bool _simpan = false;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    if (e != null) {
      _tanggal       = e.tanggal;
      _jenisKegiatan = e.jenisKegiatan;
      if (e.jenisKegiatan == 'lainnya') _labelLainCtrl.text = e.labelKegiatan;
      _dosisCtrl.text   = e.dosis   ?? '';
      _catatanCtrl.text = e.catatan ?? '';
    } else {
      _tanggal = DateTime.now();
    }
  }

  @override
  void dispose() {
    _labelLainCtrl.dispose();
    _dosisCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  String get _labelAktif {
    if (_jenisKegiatan == 'lainnya') return _labelLainCtrl.text.trim();
    return _daftarKegiatan
        .firstWhere((k) => k['kode'] == _jenisKegiatan)['label']!;
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('id'),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    if (_jenisKegiatan == 'lainnya' && _labelLainCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tulis nama kegiatan terlebih dahulu')),
      );
      return;
    }
    setState(() => _simpan = true);
    try {
      final jurnal = JurnalAktivitas(
        id:             widget.edit?.id ?? '',
        periodeId:      widget.periodeId,
        tanggal:        _tanggal,
        jenisKegiatan:  _jenisKegiatan,
        labelKegiatan:  _labelAktif,
        dosis:          _dosisCtrl.text.trim().isEmpty ? null : _dosisCtrl.text.trim(),
        catatan:        _catatanCtrl.text.trim().isEmpty ? null : _catatanCtrl.text.trim(),
      );
      if (widget.edit == null) {
        unawaited(tambahJurnal(jurnal));
      } else {
        unawaited(ubahJurnal(jurnal));
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _simpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tampilDosis = _jenisDenganDosis.contains(_jenisKegiatan);

    return Scaffold(
      backgroundColor: Warna.kertas,
      appBar: AppBar(
        backgroundColor: Warna.kertas,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Warna.tinta),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.edit == null ? 'Catat Kegiatan' : 'Ubah Catatan',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Warna.tinta,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _simpan ? null : _kirim,
              child: _simpan
                  ? const SizedBox(
                width: 16, height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: Warna.daun),
              )
                  : const Text(
                'Simpan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Warna.daun,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Tanggal ──────────────────────────────────────────────
            _Label('Tanggal'),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pilihTanggal,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Warna.kabupaten),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18, color: Warna.kulit2),
                    const SizedBox(width: 10),
                    Text(
                      tanggalPanjang(_tanggal),
                      style: const TextStyle(fontSize: 15, color: Warna.tinta),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Jenis kegiatan ───────────────────────────────────────
            _Label('Jenis kegiatan'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _daftarKegiatan.map((k) {
                final terpilih = _jenisKegiatan == k['kode'];
                return GestureDetector(
                  onTap: () => setState(() => _jenisKegiatan = k['kode']!),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: terpilih ? Warna.daun : Warna.kertas,
                      border: Border.all(
                        color: terpilih ? Warna.daun : Warna.kabupaten,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      k['label']!,
                      style: TextStyle(
                        fontSize: 14,
                        color: terpilih ? Colors.white : Warna.tinta,
                        fontWeight: terpilih ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            // ── Nama kegiatan (hanya jika "Lainnya") ─────────────────
            if (_jenisKegiatan == 'lainnya') ...[
              const SizedBox(height: 20),
              _Label('Nama kegiatan'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _labelLainCtrl,
                decoration: _inputDeko('Contoh: Pasang jaring tikus'),
                textCapitalization: TextCapitalization.sentences,
                validator: (v) {
                  if (_jenisKegiatan == 'lainnya' && (v == null || v.trim().isEmpty)) {
                    return 'Nama kegiatan wajib diisi';
                  }
                  return null;
                },
              ),
            ],

            // ── Dosis (hanya pemupukan / penyemprotan) ───────────────
            if (tampilDosis) ...[
              const SizedBox(height: 20),
              _Label('Dosis / takaran (opsional)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _dosisCtrl,
                decoration: _inputDeko(
                  _jenisKegiatan == 'pemupukan'
                      ? 'Contoh: Urea 50 kg/ha, Phonska 100 kg/ha'
                      : 'Contoh: Decis 2 ml/L, semprot 3 tangki',
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
            ],

            // ── Catatan ───────────────────────────────────────────────
            const SizedBox(height: 20),
            _Label('Catatan (opsional)'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _catatanCtrl,
              decoration: _inputDeko('Tambahkan catatan tambahan di sini…'),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  final String teks;
  const _Label(this.teks);

  @override
  Widget build(BuildContext context) => Text(
    teks,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Warna.kulit2,
    ),
  );
}

InputDecoration _inputDeko(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: Warna.kulit2, fontSize: 14),
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: Warna.kabupaten),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: Warna.kabupaten),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: Warna.daun, width: 1.5),
  ),
);