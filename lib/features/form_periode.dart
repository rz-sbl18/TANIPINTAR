import 'dart:async';

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import '../widgets/bentuk.dart';

class FormPeriode extends StatefulWidget {
  final Lahan lahan;
  const FormPeriode({super.key, required this.lahan});

  @override
  State<FormPeriode> createState() => _FormPeriodeState();
}

class _FormPeriodeState extends State<FormPeriode> {
  final _anggaran = TextEditingController();
  final _varietas = TextEditingController();
  int _komoditas = 0; // 0 = padi, 1 = ubi
  DateTime _tanggal = DateTime.now();
  String? _pesan;

  Color get _warna => _komoditas == 1 ? Warna.ubi : Warna.daun;

  @override
  void dispose() {
    _anggaran.dispose();
    _varietas.dispose();
    super.dispose();
  }

  Future<void> _gantiTanggal() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (dipilih != null) setState(() => _tanggal = dipilih);
  }

  void _simpan() {
    if (_varietas.text.trim().isEmpty) {
      setState(() => _pesan = 'Isi jenis tanaman. Contoh: Ciherang, IR64, Madu Merah');
      return;
    }
    final angka = _anggaran.text.replaceAll(RegExp(r'[^0-9]'), '');
    final anggaran = int.tryParse(angka) ?? 0;
    if (anggaran <= 0) {
      setState(() => _pesan = 'Isi anggaran awal. Contoh: 4500000');
      return;
    }
    final periode = Periode(
      id: idBaru('periode'),
      lahanId: widget.lahan.id,
      lahanNama: widget.lahan.nama,
      komoditas: _komoditas == 1 ? 'ubi' : 'padi',
      varietas: _varietas.text.trim(),
      tanggalMulai: _tanggal,
      anggaran: anggaran,
      status: 'berjalan',
    );
    unawaited(simpanPeriode(periode));
    Navigator.of(context).pop();
  }

  InputDecoration _hias(String label, {String? petunjuk}) {
    return InputDecoration(
      labelText: label,
      hintText: petunjuk,
      labelStyle: const TextStyle(fontSize: 14, color: Warna.kulit2),
      hintStyle: const TextStyle(fontSize: 14, color: Warna.kabupaten),
      filled: true,
      fillColor: Warna.kertas,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Warna.kabupaten),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Warna.kabupaten),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _warna, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lahan = widget.lahan;
    return Scaffold(
      backgroundColor: Warna.kulit,
      appBar: AppBar(
        backgroundColor: _warna,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Mulai musim tanam',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Info lahan ────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Warna.kertas,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Warna.kabupaten.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _warna.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.grass_rounded,
                                color: _warna, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lahan.nama,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Warna.tinta),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${lahan.luasTeks} · ${lahan.labelPenguasaan}',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: Warna.kulit2),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Pilih tanaman ─────────────────────────────
                    LabelBagian('Tanaman'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _KartuKomoditas(
                          label: 'Padi',
                          ikon: Icons.grass_rounded,
                          dipilih: _komoditas == 0,
                          warna: Warna.daun,
                          onTap: () =>
                              setState(() => _komoditas = 0),
                        ),
                        const SizedBox(width: 10),
                        _KartuKomoditas(
                          label: 'Ubi jalar',
                          ikon: Icons.eco_rounded,
                          dipilih: _komoditas == 1,
                          warna: Warna.ubi,
                          onTap: () =>
                              setState(() => _komoditas = 1),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Jenis tanaman ─────────────────────────────
                    LabelBagian('Jenis Tanaman'),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _varietas,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(
                          fontSize: 15, color: Warna.tinta),
                      decoration: _hias(
                        'Jenis tanaman',
                        petunjuk: _komoditas == 1
                            ? 'Contoh: Madu Merah, Cilembu'
                            : 'Contoh: Ciherang, IR64, Inpari 32',
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Tanggal tanam ─────────────────────────────
                    LabelBagian('Tanggal Tanam'),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _gantiTanggal,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: Warna.kertas,
                          borderRadius: BorderRadius.circular(12),
                          border:
                          Border.all(color: Warna.kabupaten),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded,
                                size: 18, color: _warna),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tanggalPanjang(_tanggal),
                                style: const TextStyle(
                                    fontSize: 15,
                                    color: Warna.tinta),
                              ),
                            ),
                            const Text('Ganti',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Warna.kulit2)),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Anggaran ──────────────────────────────────
                    LabelBagian('Anggaran Awal'),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _anggaran,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                          fontSize: 15, color: Warna.tinta),
                      decoration: _hias('Anggaran awal (Rp)',
                          petunjuk: 'Contoh: 4500000'),
                    ),

                    if (lahan.penguasaan == 'sewa') ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: Warna.emas.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: Warna.emas.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline_rounded,
                                size: 15,
                                color: Warna.emas
                                    .withValues(alpha: 0.8)),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Lahan sewa: biaya sewa nanti dicatat sebagai biaya. '
                                    'Patokan: Rp1.500.000 per tahun, atau sekitar Rp500.000 per musim.',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Warna.kulit2,
                                    height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // ── Pesan error ───────────────────────────────
                    if (_pesan != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: Warna.bahaya.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color:
                              Warna.bahaya.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                size: 15, color: Warna.bahaya),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_pesan!,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Warna.bahaya)),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // ── Footer simpan ─────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              decoration: BoxDecoration(
                color: Warna.kertas,
                border: Border(
                    top: BorderSide(
                        color: Warna.kabupaten, width: 1)),
              ),
              child: SizedBox(
                height: 50,
                width: double.infinity,
                child: FilledButton(
                  onPressed: _simpan,
                  style: FilledButton.styleFrom(
                    backgroundColor: _warna,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text(
                    'Mulai musim',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Kartu pilihan komoditas ──────────────────────────────────────────────────

class _KartuKomoditas extends StatelessWidget {
  final String label;
  final IconData ikon;
  final bool dipilih;
  final Color warna;
  final VoidCallback onTap;

  const _KartuKomoditas({
    required this.label,
    required this.ikon,
    required this.dipilih,
    required this.warna,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: dipilih ? warna : Warna.kertas,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: dipilih ? warna : Warna.kabupaten,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                ikon,
                size: 24,
                color: dipilih ? Colors.white : Warna.kulit2,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: dipilih ? Colors.white : Warna.tinta,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}