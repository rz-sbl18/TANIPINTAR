import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import '../core/format.dart';
import '../core/hitung.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import '../widgets/bentuk.dart';

class FormPenjualan extends ConsumerStatefulWidget {
  const FormPenjualan({super.key, required this.periode, this.penjualanAwal});
  final Periode periode;
  final Penjualan? penjualanAwal; // null = tambah baru, diisi = edit

  @override
  ConsumerState<FormPenjualan> createState() => _FormPenjualanState();
}

class _FormPenjualanState extends ConsumerState<FormPenjualan> {
  final _formKey = GlobalKey<FormState>();
  final _uangCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();
  DateTime _tanggal = DateTime.now();
  bool _menyimpan = false;

  Periode get _periode => widget.periode;
  bool get _modeEdit => widget.penjualanAwal != null;

  int get _uangInput =>
      int.tryParse(_uangCtrl.text.replaceAll('.', '').replaceAll(',', '')) ?? 0;

  @override
  void initState() {
    super.initState();
    final pj = widget.penjualanAwal;
    if (pj != null) {
      _tanggal = pj.tanggal;
      _uangCtrl.text = pj.totalUang.toString();
      _catatanCtrl.text = pj.catatan;
    }
  }

  @override
  void dispose() {
    _uangCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: _periode.tanggalMulai,
      lastDate: DateTime.now(),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    if (_uangInput <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan jumlah uang penjualan')),
      );
      return;
    }

    setState(() => _menyimpan = true);

    final penjualan = Penjualan(
      id: widget.penjualanAwal?.id ??
          idBaruSub('periode', _periode.id, 'penjualan'),
      periodeId: _periode.id,
      komoditas: _periode.komoditas,
      tanggal: _tanggal,
      totalUang: _uangInput,
      catatan: _catatanCtrl.text.trim(),
    );

    if (_modeEdit) {
      unawaited(editPenjualan(penjualan).catchError((Object e) => debugPrint('$e')));
    } else {
      unawaited(simpanPenjualan(penjualan).catchError((Object e) => debugPrint('$e')));
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final warna = _periode.komoditas == 'padi' ? Warna.padi : Warna.ubi;

    final bagianPreview = _periode.komoditas == 'ubi'
        ? Hitung.bagianPemilikUang(_uangInput, 0)
        : 0;

    return Scaffold(
      backgroundColor: Warna.latar,
      appBar: AppBar(
        backgroundColor: Warna.latar,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Warna.tinta,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _modeEdit ? 'Edit penjualan' : 'Catat penjualan',
          style: const TextStyle(
            color: Warna.tinta,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Info musim
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.agriculture, color: warna, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${_periode.labelKomoditas} · ${_periode.lahanNama}',
                      style: TextStyle(
                        color: warna,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tanggal
            GestureDetector(
              onTap: _pilihTanggal,
              child: AbsorbPointer(
                child: TextFormField(
                  decoration: hiasInput('Tanggal penjualan',
                      petunjuk: 'Pilih tanggal'),
                  controller: TextEditingController(
                    text: tanggalPanjang(_tanggal),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Total uang penjualan
            TextFormField(
              controller: _uangCtrl,
              decoration: hiasInput(
                'Total uang penjualan (Rp)',
                petunjuk: 'Contoh: 5000000',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                return null;
              },
            ),
            const SizedBox(height: 8),

            // Preview bagian pemilik
            if (_uangInput > 0) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Warna.garis),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Perkiraan bagian pemilik lahan',
                      style: TextStyle(
                        color: Warna.redup,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (_periode.komoditas == 'ubi') ...[
                      Text(
                        '1/4 dari ${rupiah(_uangInput)}',
                        style:
                        const TextStyle(color: Warna.redup, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rupiah(bagianPreview),
                        style: TextStyle(
                          color: warna,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ] else ...[
                      const Text(
                        'Bagian dari karung dihitung di laporan',
                        style: TextStyle(color: Warna.redup, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Catatan
            TextFormField(
              controller: _catatanCtrl,
              decoration: hiasInput('Catatan (opsional)',
                  petunjuk: 'Harga per kg, nama pembeli, dll.'),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Tombol simpan
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _menyimpan ? null : _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: warna,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _menyimpan
                    ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
                    : Text(
                  _modeEdit ? 'Simpan perubahan' : 'Simpan penjualan',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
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