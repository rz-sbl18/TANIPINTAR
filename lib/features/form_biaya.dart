import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/hitung.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import '../widgets/bentuk.dart';

class FormBiaya extends ConsumerStatefulWidget {
  final Periode periode;
  final Biaya? biayaAwal; // null = tambah baru, diisi = edit
  const FormBiaya({super.key, required this.periode, this.biayaAwal});

  @override
  ConsumerState<FormBiaya> createState() => _FormBiayaState();
}

class _FormBiayaState extends ConsumerState<FormBiaya> {
  int _jenisIndex = 0;
  final _jumlahCtrl = TextEditingController();
  DateTime _tanggal = DateTime.now();

  int _orang = 1;
  int _hari = 1;
  int _upahSehari = 80000;
  final _upahSehariCtrl = TextEditingController(text: '80000');
  final _catatanCtrl = TextEditingController();

  String? _pesan;

  bool get _modeEdit => widget.biayaAwal != null;

  Color get _warna =>
      widget.periode.komoditas == 'ubi' ? Warna.ubi : Warna.daun;

  bool get _modeUpah => jenisBiayaList[_jenisIndex] == 'Upah';

  int get _jumlahUpah =>
      Hitung.upah(orang: _orang, hari: _hari, upahSehari: _upahSehari);

  @override
  void initState() {
    super.initState();
    final b = widget.biayaAwal;
    if (b != null) {
      _jenisIndex = jenisBiayaList.indexOf(b.jenis).clamp(0, jenisBiayaList.length - 1);
      _tanggal = b.tanggal;
      _catatanCtrl.text = b.catatan;
      if (b.jenis == 'Upah' && b.upahOrang != null) {
        _orang = b.upahOrang!;
        _hari = b.upahHari ?? 1;
        _upahSehari = b.upahSehari ?? 80000;
        _upahSehariCtrl.text = _upahSehari.toString();
      } else {
        _jumlahCtrl.text = b.jumlah.toString();
      }
    }
  }

  @override
  void dispose() {
    _jumlahCtrl.dispose();
    _upahSehariCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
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
    int jumlah;
    int? upahOrang, upahHari, upahSehariVal;

    if (_modeUpah) {
      jumlah = _jumlahUpah;
      upahOrang = _orang;
      upahHari = _hari;
      upahSehariVal = _upahSehari;
      if (jumlah <= 0) {
        setState(() => _pesan = 'Isi jumlah orang, hari, dan upah per hari.');
        return;
      }
    } else {
      final teks = _jumlahCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
      jumlah = int.tryParse(teks) ?? 0;
      if (jumlah <= 0) {
        setState(() => _pesan = 'Isi jumlah biaya. Contoh: 150000');
        return;
      }
    }

    final biaya = Biaya(
      id: widget.biayaAwal?.id ?? idBaruSub('periode', widget.periode.id, 'biaya'),
      periodeId: widget.periode.id,
      jenis: jenisBiayaList[_jenisIndex],
      jumlah: jumlah,
      tanggal: _tanggal,
      catatan: _catatanCtrl.text.trim(),
      upahOrang: upahOrang,
      upahHari: upahHari,
      upahSehari: upahSehariVal,
    );

    if (_modeEdit) {
      unawaited(editBiaya(biaya));
    } else {
      unawaited(simpanBiaya(biaya));
    }
    Navigator.of(context).pop();
  }

  Widget _stepper({
    required String label,
    required int nilai,
    required VoidCallback kurang,
    required VoidCallback tambah,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600, color: Warna.tinta),
          ),
        ),
        _TombolStepper(ikon: Icons.remove, onTap: kurang, warna: _warna),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '$nilai',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: _warna),
          ),
        ),
        _TombolStepper(ikon: Icons.add, onTap: tambah, warna: _warna),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final biayaAsync = ref.watch(biayaProvider(widget.periode.id));
    final int totalSudah = biayaAsync.maybeWhen(
      data: (daftar) => daftar.fold<int>(0, (s, b) => s + b.jumlah),
      orElse: () => 0,
    );
    final int sisa = (widget.periode.anggaran - totalSudah).toInt();

    return Scaffold(
      backgroundColor: Warna.kulit,
      appBar: AppBar(
        backgroundColor: _warna,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _modeEdit ? 'Edit biaya' : 'Catat biaya',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Info periode ──────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _warna.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.agriculture_rounded,
                            color: _warna, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${widget.periode.labelKomoditas} · ${widget.periode.lahanNama}',
                            style: TextStyle(
                              color: _warna,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Jenis biaya ───────────────────────────────────────
                  LabelBagian('Jenis Biaya'),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: jenisBiayaList.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final dipilih = i == _jenisIndex;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _jenisIndex = i;
                            _pesan = null;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding:
                            const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: dipilih ? _warna : Warna.kertas,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: dipilih ? _warna : Warna.kabupaten,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              jenisBiayaList[i],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: dipilih ? Colors.white : Warna.tinta,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Jumlah / rincian upah ─────────────────────────────
                  if (_modeUpah) ...[
                    LabelBagian('Rincian Upah'),
                    const SizedBox(height: 14),
                    _stepper(
                      label: 'Jumlah orang',
                      nilai: _orang,
                      kurang: () =>
                          setState(() => _orang = (_orang - 1).clamp(1, 999)),
                      tambah: () => setState(() => _orang++),
                    ),
                    const SizedBox(height: 12),
                    _stepper(
                      label: 'Jumlah hari',
                      nilai: _hari,
                      kurang: () =>
                          setState(() => _hari = (_hari - 1).clamp(1, 999)),
                      tambah: () => setState(() => _hari++),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _upahSehariCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                          fontSize: 15, color: Warna.tinta),
                      decoration: _hias(
                          'Upah per orang per hari (Rp)',
                          petunjuk: '80000'),
                      onChanged: (v) {
                        final angka = int.tryParse(
                            v.replaceAll(RegExp(r'[^0-9]'), '')) ??
                            0;
                        setState(() => _upahSehari = angka);
                      },
                    ),
                    const SizedBox(height: 10),
                    // Preview total upah
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _warna.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$_orang orang × $_hari hari × ${rupiah(_upahSehari)}',
                            style: const TextStyle(
                                fontSize: 13, color: Warna.kulit2),
                          ),
                          Text(
                            rupiah(_jumlahUpah),
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _warna),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    LabelBagian('Jumlah Biaya'),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _jumlahCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                          fontSize: 15, color: Warna.tinta),
                      decoration: _hias('Jumlah biaya (Rp)',
                          petunjuk: 'Contoh: 150000'),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // ── Tanggal ───────────────────────────────────────────
                  LabelBagian('Tanggal'),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _gantiTanggal,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: Warna.kertas,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Warna.kabupaten),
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
                                  fontSize: 15, color: Warna.tinta),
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

                  // ── Catatan ───────────────────────────────────────────
                  LabelBagian('Catatan'),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _catatanCtrl,
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: 15, color: Warna.tinta),
                    decoration: _hias('Catatan (opsional)',
                        petunjuk: 'Contoh: beli di kios Pak Hasan'),
                  ),

                  // ── Pesan error ───────────────────────────────────────
                  if (_pesan != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Warna.bahaya.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Warna.bahaya.withValues(alpha: 0.3)),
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

          // ── Footer sisa anggaran + simpan ─────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            decoration: BoxDecoration(
              color: Warna.kertas,
              border: Border(
                  top: BorderSide(color: Warna.kabupaten, width: 1)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Sisa anggaran',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Warna.kulit2)),
                    Text(
                      rupiah(sisa),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: sisa >= 0 ? Warna.tinta : Warna.bahaya,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _simpan,
                    style: FilledButton.styleFrom(
                      backgroundColor: _warna,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _modeEdit ? 'Simpan perubahan' : 'Simpan biaya',
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TombolStepper extends StatelessWidget {
  final IconData ikon;
  final VoidCallback onTap;
  final Color warna;
  const _TombolStepper({
    required this.ikon,
    required this.onTap,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: warna.withValues(alpha: 0.08),
          border: Border.all(color: warna.withValues(alpha: 0.4), width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(ikon, size: 20, color: warna),
      ),
    );
  }
}
