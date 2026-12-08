import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/format.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import '../widgets/bentuk.dart';

// ════════════════════════════════════════════════════════════
// FORM PANEN
// ════════════════════════════════════════════════════════════

class FormPanen extends ConsumerStatefulWidget {
  final Periode periode;
  final Panen? panenAwal; // null = tambah baru, isi = edit

  const FormPanen({
    super.key,
    required this.periode,
    this.panenAwal,
  });

  @override
  ConsumerState<FormPanen> createState() => _FormPanenState();
}

class _FormPanenState extends ConsumerState<FormPanen> {
  final _formKey = GlobalKey<FormState>();

  // Controller untuk padi
  final _beratKgCtrl  = TextEditingController();
  final _karungCtrl   = TextEditingController();

  // Controller untuk ubi jalar
  final _beratSuperCtrl = TextEditingController();
  final _beratToCtrl    = TextEditingController();
  final _beratOutCtrl   = TextEditingController();

  // Controller bersama
  final _catatanCtrl = TextEditingController();

  late DateTime _tanggal;
  bool _menyimpan = false;

  bool get _isPadi => widget.periode.komoditas != 'ubi';

  bool get _modeEdit => widget.panenAwal != null;

  @override
  void initState() {
    super.initState();
    final p = widget.panenAwal;
    if (p != null) {
      // Mode edit — isi dari data yang ada
      _tanggal = p.tanggal;
      _catatanCtrl.text = p.catatan;
      if (_isPadi) {
        _beratKgCtrl.text =
        p.beratKg != null ? _angka(p.beratKg!) : '';
        _karungCtrl.text =
        p.karung != null ? p.karung.toString() : '';
      } else {
        _beratSuperCtrl.text =
        p.beratSuper != null ? _angka(p.beratSuper!) : '';
        _beratToCtrl.text =
        p.beratTo != null ? _angka(p.beratTo!) : '';
        _beratOutCtrl.text =
        p.beratOut != null ? _angka(p.beratOut!) : '';
      }
    } else {
      _tanggal = DateTime.now();
    }
  }

  String _angka(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _beratKgCtrl.dispose();
    _karungCtrl.dispose();
    _beratSuperCtrl.dispose();
    _beratToCtrl.dispose();
    _beratOutCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  /// Ubah teks berat ke angka. Titik = pemisah ribuan ("1.000" = 1000),
  /// koma = desimal ("1,5" = 1.5). Mengembalikan null jika formatnya salah.
  double? _ke(String t) {
    final bersih = t.replaceAll('.', '').replaceAll(',', '.');
    final v = double.tryParse(bersih);
    return (v == null || v.isNaN || v.isInfinite || v < 0) ? null : v;
  }

  void _salahFormat() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Angka tidak benar. Contoh: 1000 atau 1,5'),
      ),
    );
  }

  // ── Pilih tanggal ────────────────────────────────────────
  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: widget.periode.tanggalMulai,
      lastDate: DateTime.now().add(const Duration(days: 1)),
      locale: const Locale('id', 'ID'),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  // ── Simpan ───────────────────────────────────────────────
  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);

    try {
      final periodeId = widget.periode.id;

      double? beratKg;
      int?    karung;
      double? beratSuper;
      double? beratTo;
      double? beratOut;

      if (_isPadi) {
        final tKg = _beratKgCtrl.text.trim();
        if (tKg.isNotEmpty) beratKg = _ke(tKg);
        final tKrg = _karungCtrl.text.trim();
        if (tKrg.isNotEmpty) karung = int.tryParse(tKrg);
        if (tKg.isNotEmpty && beratKg == null || tKrg.isNotEmpty && karung == null) return _salahFormat();
      } else {
        final tS = _beratSuperCtrl.text.trim();
        if (tS.isNotEmpty) { beratSuper = _ke(tS); if (beratSuper == null) return _salahFormat(); }
        final tT = _beratToCtrl.text.trim();
        if (tT.isNotEmpty) { beratTo = _ke(tT); if (beratTo == null) return _salahFormat(); }
        final tO = _beratOutCtrl.text.trim();
        if (tO.isNotEmpty) { beratOut = _ke(tO); if (beratOut == null) return _salahFormat(); }
      }

      final catatan = _catatanCtrl.text.trim();

      if (_modeEdit) {
        // Edit — gunakan id yang sudah ada
        final edited = Panen(
          id:          widget.panenAwal!.id,
          periodeId:   periodeId,
          komoditas:   widget.periode.komoditas,
          tanggal:     _tanggal,
          catatan:     catatan,
          beratKg:     beratKg,
          karung:      karung,
          beratSuper:  beratSuper,
          beratTo:     beratTo,
          beratOut:    beratOut,
        );
        unawaited(editPanen(edited));
      } else {
        // Baru
        final id = idBaruSub('periode', periodeId, 'panen');
        final baru = Panen(
          id:          id,
          periodeId:   periodeId,
          komoditas:   widget.periode.komoditas,
          tanggal:     _tanggal,
          catatan:     catatan,
          beratKg:     beratKg,
          karung:      karung,
          beratSuper:  beratSuper,
          beratTo:     beratTo,
          beratOut:    beratOut,
        );
        unawaited(simpanPanen(baru));
      }

      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  // ── Hapus (hanya mode edit) ──────────────────────────────
  Future<void> _hapus() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus catatan panen?'),
        content: const Text('Data ini tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Warna.bahaya),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _menyimpan = true);
    try {
      unawaited(hapusPanen(widget.periode.id, widget.panenAwal!.id));
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus: $e')),
        );
      }
      setState(() => _menyimpan = false);
    }
  }

  // ── Build ────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final aksen = _isPadi ? Warna.daun : Warna.ubi;

    return Scaffold(
      backgroundColor: Warna.kulit,
      appBar: AppBar(
        title: Text(_modeEdit ? 'Edit Panen' : 'Catat Panen'),
        actions: [
          if (_modeEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: Warna.bahaya,
              onPressed: _menyimpan ? null : _hapus,
              tooltip: 'Hapus',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Info periode ──────────────────────────────
            _KartuInfo(periode: widget.periode, aksen: aksen),
            const SizedBox(height: 20),

            // ── Tanggal ───────────────────────────────────
            LabelBagian('Tanggal panen'),
            _TombolTanggal(
              tanggal: _tanggal,
              onTap: _pilihTanggal,
              aksen: aksen,
            ),
            const SizedBox(height: 20),

            // ── Berat / jumlah ────────────────────────────
            LabelBagian(_isPadi ? 'Hasil panen' : 'Berat per kelas'),
            if (_isPadi) ...[
              _inputBerat(
                label: 'Berat (kg)',
                ctrl: _beratKgCtrl,
                aksen: aksen,
                wajib: true,
              ),
              const SizedBox(height: 12),
              _inputAngka(
                label: 'Jumlah karung',
                ctrl: _karungCtrl,
                aksen: aksen,
              ),
            ] else ...[
              _inputBerat(
                label: 'Berat super (kg)',
                ctrl: _beratSuperCtrl,
                aksen: aksen,
              ),
              const SizedBox(height: 12),
              _inputBerat(
                label: 'Berat TO (kg)',
                ctrl: _beratToCtrl,
                aksen: aksen,
              ),
              const SizedBox(height: 12),
              _inputBerat(
                label: 'Berat out/afkir (kg)',
                ctrl: _beratOutCtrl,
                aksen: aksen,
              ),
            ],
            const SizedBox(height: 20),

            // ── Catatan ───────────────────────────────────
            LabelBagian('Catatan (opsional)'),
            TextFormField(
              controller: _catatanCtrl,
              decoration: hiasInput(
                'Catatan',
                petunjuk: 'Misal: cuaca saat panen, kondisi lahan...',
                warna: aksen,
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 32),

            // ── Tombol simpan ─────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _menyimpan ? null : _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: aksen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _menyimpan
                    ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
                    : Text(
                  _modeEdit ? 'Simpan perubahan' : 'Simpan panen',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ── Helper input ─────────────────────────────────────────
  Widget _inputBerat({
    required String label,
    required TextEditingController ctrl,
    required Color aksen,
    bool wajib = false,
  }) {
    return TextFormField(
      controller: ctrl,
      decoration: hiasInput(
        label,
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Text(
            'kg',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: Warna.kulit2,
            ),
          ),
        ),
        warna: aksen,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      ],
      validator: wajib
          ? (v) {
        if (v == null || v.trim().isEmpty) {
          return 'Berat wajib diisi';
        }
        return null;
      }
          : null,
    );
  }

  Widget _inputAngka({
    required String label,
    required TextEditingController ctrl,
    required Color aksen,
  }) {
    return TextFormField(
      controller: ctrl,
      decoration: hiasInput(label, warna: aksen),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }
}

// ════════════════════════════════════════════════════════════
// WIDGET PEMBANTU
// ════════════════════════════════════════════════════════════

class _KartuInfo extends StatelessWidget {
  final Periode periode;
  final Color aksen;
  const _KartuInfo({required this.periode, required this.aksen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: aksen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: aksen.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.grass_rounded, color: aksen, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${periode.labelKomoditas}  ${periode.lahanNama}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: aksen,
                  ),
                ),
                if (periode.varietas.isNotEmpty)
                  Text(
                    'Varietas: ${periode.varietas}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: Warna.kulit2,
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

class _TombolTanggal extends StatelessWidget {
  final DateTime tanggal;
  final VoidCallback onTap;
  final Color aksen;
  const _TombolTanggal({
    required this.tanggal,
    required this.onTap,
    required this.aksen,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Warna.kabupaten, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined, color: aksen, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                tanggalPanjang(tanggal),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: Warna.tinta,
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down, color: Warna.kulit2),
          ],
        ),
      ),
    );
  }
}