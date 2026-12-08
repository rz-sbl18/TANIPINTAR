import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../core/tema.dart';

// ══════════════════════════════════════════════════════════════════════════════
// DATA REFERENSI
// Sumber: Rekomendasi umum Kementan RI / Balitbangtan
// Angka adalah estimasi — petani tetap perlu menyesuaikan dengan kondisi lokal
// ══════════════════════════════════════════════════════════════════════════════

// Satuan lahan ke m²
const _konversiSatuan = {
  'Hektar (ha)':   10000.0,
  'Are':           100.0,
  'Meter persegi': 1.0,
  'Bata / Tumbak': 14.064,
};

// Rekomendasi per hektar (10.000 m²)
const _padiPerHa = {
  'benih_pindah':   25.0,   // kg
  'benih_sebar':    40.0,   // kg
  'urea':          200.0,   // kg
  'npk_phonska':   300.0,   // kg
  'organik':      1000.0,   // kg
};

const _ubiPerHa = {
  'stek':        33000.0,  // batang (jarak 30×100 cm)
  'urea':          100.0,  // kg
  'sp36':          100.0,  // kg
  'kcl':           150.0,  // kg
  'organik':      2000.0,  // kg
};

// Harga satuan default (Rp) — user bisa ubah
const _hargaDefaultPadi = {
  'benih':   15000,  // per kg
  'urea':     2300,  // per kg (subsidi)
  'npk':      2300,  // per kg (subsidi)
  'organik':   800,  // per kg
};

const _hargaDefaultUbi = {
  'stek':      500,   // per batang
  'urea':     2300,   // per kg
  'sp36':     2400,   // per kg
  'kcl':      2600,   // per kg
  'organik':   800,   // per kg
};

// ══════════════════════════════════════════════════════════════════════════════

class LayarKalkulator extends StatefulWidget {
  const LayarKalkulator({super.key});

  @override
  State<LayarKalkulator> createState() => _LayarKalkulatorState();
}

class _LayarKalkulatorState extends State<LayarKalkulator> {
  final _luasCtrl = TextEditingController();
  String _satuan = 'Hektar (ha)';
  String _komoditas = 'Padi';
  String _caraTanamPadi = 'Pindah tanam'; // atau 'Tanam langsung/sebar'
  bool _tampilOrganik = false;
  bool _sudahHitung = false;

  // Hasil perhitungan
  Map<String, double> _hasilKebutuhan = {};
  Map<String, int> _harga = {};
  double _luasM2 = 0;

  @override
  void dispose() {
    _luasCtrl.dispose();
    super.dispose();
  }

  void _hitung() {
    final luas = double.tryParse(_luasCtrl.text.replaceAll(',', '.'));
    if (luas == null || luas <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan luas lahan yang valid')),
      );
      return;
    }

    final m2 = luas * _konversiSatuan[_satuan]!;
    final faktor = m2 / 10000.0; // per hektar

    Map<String, double> hasil = {};
    Map<String, int> harga = {};

    if (_komoditas == 'Padi') {
      final benih = _caraTanamPadi == 'Pindah tanam'
          ? _padiPerHa['benih_pindah']!
          : _padiPerHa['benih_sebar']!;
      hasil = {
        'Benih padi': benih * faktor,
        'Pupuk Urea': _padiPerHa['urea']! * faktor,
        'Pupuk NPK Phonska': _padiPerHa['npk_phonska']! * faktor,
        if (_tampilOrganik) 'Pupuk organik': _padiPerHa['organik']! * faktor,
      };
      harga = {
        'Benih padi':        _hargaDefaultPadi['benih']!,
        'Pupuk Urea':        _hargaDefaultPadi['urea']!,
        'Pupuk NPK Phonska': _hargaDefaultPadi['npk']!,
        if (_tampilOrganik) 'Pupuk organik': _hargaDefaultPadi['organik']!,
      };
    } else {
      hasil = {
        'Bibit stek': _ubiPerHa['stek']! * faktor,
        'Pupuk Urea': _ubiPerHa['urea']! * faktor,
        'Pupuk SP-36': _ubiPerHa['sp36']! * faktor,
        'Pupuk KCl': _ubiPerHa['kcl']! * faktor,
        if (_tampilOrganik) 'Pupuk organik': _ubiPerHa['organik']! * faktor,
      };
      harga = {
        'Bibit stek':   _hargaDefaultUbi['stek']!,
        'Pupuk Urea':   _hargaDefaultUbi['urea']!,
        'Pupuk SP-36':  _hargaDefaultUbi['sp36']!,
        'Pupuk KCl':    _hargaDefaultUbi['kcl']!,
        if (_tampilOrganik) 'Pupuk organik': _hargaDefaultUbi['organik']!,
      };
    }

    setState(() {
      _hasilKebutuhan = hasil;
      _harga = harga;
      _luasM2 = m2;
      _sudahHitung = true;
    });
  }

  int _totalModal() {
    int total = 0;
    for (final item in _hasilKebutuhan.entries) {
      total += (_hasilKebutuhan[item.key]! * (_harga[item.key] ?? 0)).round();
    }
    return total;
  }

  String _satuanKebutuhan(String nama) {
    if (nama == 'Bibit stek') return 'batang';
    return 'kg';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Warna.kertas,
      appBar: AppBar(
        backgroundColor: Warna.kertas,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Warna.tinta),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Kalkulator Kebutuhan Tani',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Warna.tinta),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Form input ─────────────────────────────────────────────
          _KartuSection(
            judul: 'Data Lahan',
            anak: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Komoditas
                _Label('Komoditas'),
                const SizedBox(height: 8),
                Row(
                  children: ['Padi', 'Ubi jalar'].map((k) {
                    final terpilih = _komoditas == k;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _komoditas = k;
                          _sudahHitung = false;
                        }),
                        child: Container(
                          margin: EdgeInsets.only(right: k == 'Padi' ? 8 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: terpilih ? Warna.daun : Warna.kertas,
                            border: Border.all(color: terpilih ? Warna.daun : Warna.kabupaten),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            k,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: terpilih ? Colors.white : Warna.tinta,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // Cara tanam padi
                if (_komoditas == 'Padi') ...[
                  const SizedBox(height: 16),
                  _Label('Cara tanam'),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Pindah tanam', 'Tanam langsung/sebar'].map((c) {
                      final terpilih = _caraTanamPadi == c;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _caraTanamPadi = c;
                            _sudahHitung = false;
                          }),
                          child: Container(
                            margin: EdgeInsets.only(right: c == 'Pindah tanam' ? 8 : 0),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: terpilih ? Warna.hutan.withValues(alpha: 0.1) : Warna.kertas,
                              border: Border.all(
                                color: terpilih ? Warna.hutan : Warna.kabupaten,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              c,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: terpilih ? FontWeight.w600 : FontWeight.normal,
                                color: terpilih ? Warna.hutan : Warna.tinta,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 16),

                // Luas lahan
                _Label('Luas lahan'),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _luasCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
                        ],
                        decoration: InputDecoration(
                          hintText: '0',
                          hintStyle: const TextStyle(color: Warna.kulit2),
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
                        ),
                        onChanged: (_) => setState(() => _sudahHitung = false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        initialValue: _satuan,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Warna.kabupaten),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Warna.kabupaten),
                          ),
                        ),
                        items: _konversiSatuan.keys
                            .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13))))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() { _satuan = v; _sudahHitung = false; });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Pupuk organik opsional
                Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _tampilOrganik,
                        activeColor: Warna.daun,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        onChanged: (v) => setState(() {
                          _tampilOrganik = v ?? false;
                          _sudahHitung = false;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Hitung juga kebutuhan pupuk organik',
                      style: TextStyle(fontSize: 14, color: Warna.tinta),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _hitung,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Warna.daun,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text(
                      'Hitung Kebutuhan',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Hasil ─────────────────────────────────────────────────
          if (_sudahHitung) ...[
            const SizedBox(height: 16),
            _KartuSection(
              judul: 'Estimasi Kebutuhan',
              subjudul: _deskripsiLuas(),
              anak: Column(
                children: [
                  ..._hasilKebutuhan.entries.map((e) => _BarisHasil(
                    nama: e.key,
                    jumlah: e.value,
                    satuan: _satuanKebutuhan(e.key),
                    hargaSatuan: _harga[e.key] ?? 0,
                    onUbahHarga: (h) => setState(() => _harga[e.key] = h),
                  )),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Warna.daun.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Warna.daun.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Estimasi total modal',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Warna.tinta),
                        ),
                        Text(
                          rupiah(_totalModal()),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Warna.daun),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Warna.kabupaten.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 16, color: Warna.kulit2),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Angka ini adalah estimasi berdasarkan rekomendasi umum. '
                          'Kebutuhan aktual dapat berbeda tergantung kondisi lahan, '
                          'varietas tanaman, dan anjuran penyuluh setempat. '
                          'Harga pupuk dapat diubah sesuai harga di daerah Anda.',
                      style: const TextStyle(fontSize: 12, color: Warna.kulit2),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _deskripsiLuas() {
    final luas = double.tryParse(_luasCtrl.text.replaceAll(',', '.')) ?? 0;
    final m2 = _luasM2;
    if (m2 >= 10000) {
      return '${(m2/10000).toStringAsFixed(2)} hektar · ${formatAngka(m2.round())} m²';
    } else {
      return '${luas.toStringAsFixed(0)} $_satuan · ${formatAngka(m2.round())} m²';
    }
  }
}

// ── Komponen UI ────────────────────────────────────────────────────────────────

class _KartuSection extends StatelessWidget {
  final String judul;
  final String? subjudul;
  final Widget anak;

  const _KartuSection({required this.judul, this.subjudul, required this.anak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Warna.kabupaten),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Warna.tinta),
          ),
          if (subjudul != null) ...[
            const SizedBox(height: 2),
            Text(subjudul!, style: const TextStyle(fontSize: 12, color: Warna.kulit2)),
          ],
          const SizedBox(height: 16),
          anak,
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String teks;
  const _Label(this.teks);

  @override
  Widget build(BuildContext context) => Text(
    teks,
    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Warna.kulit2),
  );
}

// Baris hasil: nama, jumlah, satuan, harga, subtotal
// Harga bisa diubah langsung oleh user
class _BarisHasil extends StatefulWidget {
  final String nama;
  final double jumlah;
  final String satuan;
  final int hargaSatuan;
  final void Function(int) onUbahHarga;

  const _BarisHasil({
    required this.nama,
    required this.jumlah,
    required this.satuan,
    required this.hargaSatuan,
    required this.onUbahHarga,
  });

  @override
  State<_BarisHasil> createState() => _BarisHasilState();
}

class _BarisHasilState extends State<_BarisHasil> {
  late TextEditingController _hargaCtrl;

  @override
  void initState() {
    super.initState();
    _hargaCtrl = TextEditingController(text: widget.hargaSatuan.toString());
  }

  @override
  void dispose() {
    _hargaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subtotal = (widget.jumlah * widget.hargaSatuan).round();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.nama,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Warna.tinta),
                ),
              ),
              Text(
                '${_formatJumlah(widget.jumlah)} ${widget.satuan}',
                style: const TextStyle(fontSize: 14, color: Warna.tinta),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text('Harga/satuan: Rp ', style: TextStyle(fontSize: 12, color: Warna.kulit2)),
              SizedBox(
                width: 90,
                height: 28,
                child: TextFormField(
                  controller: _hargaCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(fontSize: 12, color: Warna.tinta),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Warna.kabupaten),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Warna.kabupaten),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Warna.daun),
                    ),
                  ),
                  onChanged: (v) {
                    final h = int.tryParse(v);
                    if (h != null) widget.onUbahHarga(h);
                  },
                ),
              ),
              const Spacer(),
              Text(
                rupiah(subtotal),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Warna.tinta),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _formatJumlah(double n) {
  if (n >= 1000) return formatAngka(n.round());
  if (n == n.roundToDouble()) return n.round().toString();
  return n.toStringAsFixed(1);
}