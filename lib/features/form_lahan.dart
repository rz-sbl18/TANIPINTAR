import 'dart:async';

import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import '../widgets/bentuk.dart';

class FormLahan extends StatefulWidget {
  final Lahan? lahanAwal;
  const FormLahan({super.key, this.lahanAwal});

  @override
  State<FormLahan> createState() => _FormLahanState();
}

class _FormLahanState extends State<FormLahan> {
  final _nama = TextEditingController();
  final _luas = TextEditingController();
  int _penguasaan = 0;
  String? _pesan;

  static const _kode = ['milik', 'sewa', 'bagi'];
  static const _label = ['Milik sendiri', 'Sewa', 'Bagi hasil'];

  bool get _modeEdit => widget.lahanAwal != null;

  @override
  void initState() {
    super.initState();
    final l = widget.lahanAwal;
    if (l != null) {
      _nama.text = l.nama;
      _luas.text = l.luasBata.toString();
      _penguasaan =
          _kode.indexOf(l.penguasaan).clamp(0, _kode.length - 1);
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _luas.dispose();
    super.dispose();
  }

  void _simpan() {
    final nama = _nama.text.trim();
    final luas =
    double.tryParse(_luas.text.trim().replaceAll(',', '.'));
    if (nama.isEmpty) {
      setState(
              () => _pesan = 'Isi nama lahan dulu. Contoh: Sawah Atas.');
      return;
    }
    if (luas == null || luas <= 0) {
      setState(() => _pesan = 'Isi luas lahan dalam bata. Contoh: 20');
      return;
    }
    final lahan = Lahan(
      id: widget.lahanAwal?.id ?? idBaru('lahan'),
      nama: nama,
      luasBata: luas,
      penguasaan: _kode[_penguasaan],
    );
    if (_modeEdit) {
      unawaited(editLahan(lahan));
    } else {
      unawaited(simpanLahan(lahan));
    }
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
        borderSide: BorderSide(color: Warna.kabupaten),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Warna.kabupaten),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Warna.daun, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Warna.kulit,
      appBar: AppBar(
        backgroundColor: Warna.daun,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _modeEdit ? 'Edit lahan' : 'Tambah lahan',
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.w800),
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
                    // ── Nama lahan ────────────────────────────────
                    LabelBagian('Nama Lahan'),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _nama,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(
                          fontSize: 15, color: Warna.tinta),
                      decoration: _hias('Nama lahan',
                          petunjuk: 'Contoh: Sawah Atas'),
                    ),

                    const SizedBox(height: 20),

                    // ── Luas lahan ────────────────────────────────
                    LabelBagian('Luas Lahan'),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _luas,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      style: const TextStyle(
                          fontSize: 15, color: Warna.tinta),
                      decoration: _hias('Luas (bata)',
                          petunjuk: 'Contoh: 20'),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '1 bata = 14 m²',
                      style:
                      TextStyle(fontSize: 13, color: Warna.kulit2),
                    ),

                    const SizedBox(height: 20),

                    // ── Status penguasaan ─────────────────────────
                    LabelBagian('Status Lahan'),
                    const SizedBox(height: 10),

                    // Pilihan penguasaan sebagai segmented cards
                    Row(
                      children: List.generate(_label.length, (i) {
                        final dipilih = i == _penguasaan;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                right: i < _label.length - 1 ? 8 : 0),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _penguasaan = i),
                              child: AnimatedContainer(
                                duration:
                                const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12),
                                decoration: BoxDecoration(
                                  color: dipilih
                                      ? Warna.daun
                                      : Warna.kertas,
                                  borderRadius:
                                  BorderRadius.circular(12),
                                  border: Border.all(
                                    color: dipilih
                                        ? Warna.daun
                                        : Warna.kabupaten,
                                    width: 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _label[i],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: dipilih
                                        ? Colors.white
                                        : Warna.tinta,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),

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

            // ── Footer tombol simpan ──────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              decoration: BoxDecoration(
                color: Warna.kertas,
                border: Border(
                    top: BorderSide(color: Warna.kabupaten, width: 1)),
              ),
              child: SizedBox(
                height: 50,
                width: double.infinity,
                child: FilledButton(
                  onPressed: _simpan,
                  style: FilledButton.styleFrom(
                    backgroundColor: Warna.daun,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    _modeEdit ? 'Simpan perubahan' : 'Simpan lahan',
                    style: const TextStyle(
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