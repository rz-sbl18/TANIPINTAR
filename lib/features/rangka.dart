import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../core/format.dart';
import '../core/tema.dart';
import '../data/model.dart';
import '../data/repo.dart';
import '../widgets/bentuk.dart';
import '../widgets/navbar.dart';
import '../widgets/responsif.dart';
import 'form_biaya.dart';
import 'form_panen.dart';
import 'layar_biaya.dart';
import 'layar_laporan.dart';
import 'layar_lahan.dart';
import 'layar_jurnal.dart';
import 'layar_kalkulator.dart';
import '../screens/layar_pengingat.dart';
import '../screens/layar_kalender.dart';

class Rangka extends StatefulWidget {
  const Rangka({super.key});

  @override
  State<Rangka> createState() => _RangkaState();
}

class _RangkaState extends State<Rangka> {
  int _tab = 0;

  static const _namaTab = ['Beranda', 'Kegiatan', 'Catat', 'Laporan', 'Lahan'];

  Widget _isi() {
    switch (_tab) {
      case 0:
        return _Beranda(
          keLahan: () => setState(() => _tab = 4),
          keKegiatan: () => setState(() => _tab = 1),
        );
      case 1:
        return const _Kegiatan();
      case 2:
        return const _PilihCatat();
      case 3:
        return const LayarLaporan();
      case 4:
        return const LayarLahan();
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final nama = (user?.displayName?.isNotEmpty ?? false)
        ? user!.displayName!
        : (user?.email ?? '');

    return LayoutBuilder(
      builder: (context, batas) {
        final desktop = batas.maxWidth >= Layar.desktop;
        final konten = _konten(context, nama, desktop);

        // Laptop/desktop: menu di samping, isi di tengah.
        if (desktop) {
          return Scaffold(
            backgroundColor: Warna.kulit,
            body: Row(
              children: [
                NavbarSamping(
                  terpilih: _tab,
                  saatDipilih: (i) => setState(() => _tab = i),
                ),
                Expanded(child: konten),
              ],
            ),
          );
        }

        // HP dan tablet kecil: menu di bawah seperti semula.
        return Scaffold(
          backgroundColor: Warna.kulit,
          body: SafeArea(child: konten),
          bottomNavigationBar: NavbarBawah(
            terpilih: _tab,
            saatDipilih: (i) => setState(() => _tab = i),
          ),
        );
      },
    );
  }

  Widget _konten(BuildContext context, String nama, bool desktop) {
    final isi = Padding(
      padding: EdgeInsets.fromLTRB(
        desktop ? 32 : 20,
        desktop ? 24 : 14,
        desktop ? 32 : 20,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tanggalPanjang(DateTime.now()),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Warna.kulit2,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const _PenandaBelumTerkirim(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LayarProfil()),
                    ),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Warna.kertas,
                        shape: BoxShape.circle,
                        border: Border.all(color: Warna.kabupaten, width: 1),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        size: 20,
                        color: Warna.tinta,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _namaTab[_tab],
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Warna.tinta,
                  height: 1.1,
                ),
              ),
              if (_tab == 0) ...[
                const SizedBox(height: 2),
                Text(
                  'Halo, $nama',
                  style: const TextStyle(
                    fontSize: 15,
                    color: Warna.kulit2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Expanded(child: _isi()),
        ],
      ),
    );

    // Batasi lebar isi agar baris tidak terlalu panjang di layar besar.
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Layar.isiMaks),
        child: SizedBox.expand(child: isi),
      ),
    );
  }
}

class _PenandaBelumTerkirim extends ConsumerWidget {
  const _PenandaBelumTerkirim();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref
        .watch(adaDataBelumTerkirimProvider)
        .maybeWhen(data: (v) => v, orElse: () => false);
    if (!pending) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Tooltip(
        message: 'Disimpan di perangkat, menunggu sinyal internet untuk dikirim',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Warna.emas.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Warna.emas.withValues(alpha: 0.5)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_upload_outlined, size: 14, color: Warna.emas),
              SizedBox(width: 4),
              Text(
                'Belum terkirim',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Warna.tinta,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Beranda ──────────────────────────────────────────────────────────────────

class _Beranda extends ConsumerStatefulWidget {
  final VoidCallback keLahan;
  final VoidCallback keKegiatan;
  const _Beranda({required this.keLahan, required this.keKegiatan});

  @override
  ConsumerState<_Beranda> createState() => _BerandaState();
}

class _BerandaState extends ConsumerState<_Beranda> {
  Map<String, dynamic>? _cuaca;
  bool _memuatCuaca = true;
  String? _errorCuaca;

  @override
  void initState() {
    super.initState();
    _muatCuaca();
  }

  Future<void> _muatCuaca() async {
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
            '?latitude=-7.15&longitude=110.14'
            '&current=temperature_2m,relative_humidity_2m,weathercode,windspeed_10m'
            '&timezone=Asia%2FJakarta'
            '&forecast_days=1',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            _cuaca = data['current'] as Map<String, dynamic>?;
            _memuatCuaca = false;
          });
        }
      } else {
        if (mounted) setState(() { _errorCuaca = 'Gagal memuat cuaca'; _memuatCuaca = false; });
      }
    } catch (_) {
      if (mounted) setState(() { _errorCuaca = 'Cuaca tidak tersedia'; _memuatCuaca = false; });
    }
  }

  String _labelCuaca(int kode) {
    if (kode == 0) return 'Cerah';
    if (kode <= 3) return 'Berawan';
    if (kode <= 48) return 'Berkabut';
    if (kode <= 67) return 'Hujan';
    if (kode <= 82) return 'Hujan Lebat';
    return 'Badai';
  }

  IconData _ikonCuaca(int kode) {
    if (kode == 0) return Icons.wb_sunny_rounded;
    if (kode <= 3) return Icons.cloud_rounded;
    if (kode <= 48) return Icons.foggy;
    if (kode <= 82) return Icons.grain_rounded;
    return Icons.thunderstorm_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final periodeAsync = ref.watch(periodeBerjalanProvider);

    final cuaca = Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Warna.hutan, Warna.daun],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: _memuatCuaca
              ? const Row(children: [
            SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
            SizedBox(width: 10),
            Text('Memuat cuaca...', style: TextStyle(color: Colors.white, fontSize: 14)),
          ])
              : _errorCuaca != null
              ? Row(children: [
            const Icon(Icons.cloud_off, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Text(_errorCuaca!, style: const TextStyle(color: Colors.white, fontSize: 13)),
            const Spacer(),
            TextButton(
              onPressed: () { setState(() { _memuatCuaca = true; _errorCuaca = null; }); _muatCuaca(); },
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: Size.zero),
              child: const Text('Coba lagi', style: TextStyle(color: Colors.white, fontSize: 13)),
            ),
          ])
              : _cuaca == null
              ? const Text('Data cuaca tidak tersedia', style: TextStyle(color: Colors.white))
              : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(_ikonCuaca((_cuaca!['weathercode'] as num).toInt()), color: Colors.white, size: 32),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${(_cuaca!['temperature_2m'] as num).toStringAsFixed(1)}°C  ·  ${_labelCuaca((_cuaca!['weathercode'] as num).toInt())}',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Kelembapan ${_cuaca!['relative_humidity_2m']}%  ·  Angin ${(_cuaca!['windspeed_10m'] as num).toStringAsFixed(1)} km/jam',
                    style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        );

    final pintasan = Column(
          children: [
            Row(
              children: [
                _ShortcutBeranda(
                  ikon: Icons.menu_book_outlined,
                  label: 'Jurnal\nHarian',
                  onTap: () {
                    ref.read(periodeBerjalanProvider).whenData((daftar) {
                      if (daftar.isNotEmpty) {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => LayarJurnal(
                            periodeId: daftar.first.id,
                            namaLahan: daftar.first.lahanNama,
                          ),
                        ));
                      }
                    });
                  },
                ),
                const SizedBox(width: 10),
                _ShortcutBeranda(
                  ikon: Icons.calendar_month_outlined,
                  label: 'Kalender\nTanam',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LayarKalender()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _ShortcutBeranda(
                  ikon: Icons.alarm_outlined,
                  label: 'Pengingat\nKegiatan',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LayarPengingat()),
                  ),
                ),
                const SizedBox(width: 10),
                _ShortcutBeranda(
                  ikon: Icons.calculate_outlined,
                  label: 'Kalkulator\nTani',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LayarKalkulator()),
                  ),
                ),
              ],
            ),
          ],
        );


    final musim = periodeAsync.when(
          loading: () => const Center(child: Padding(padding: EdgeInsets.only(top: 32), child: CircularProgressIndicator())),
          error: (e, _) => Text('Data musim belum bisa dimuat.\n$e', style: const TextStyle(fontSize: 15, color: Warna.bahaya)),
          data: (daftar) {
            if (daftar.isEmpty) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Belum ada musim tanam yang berjalan.\nTambah lahan, lalu mulai musim.', style: TextStyle(fontSize: 16, color: Warna.kulit2)),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: widget.keLahan,
                      child: const Text('Ke halaman Lahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabelBagian('Musim Berjalan'),
                const SizedBox(height: 12),
                GridKartu(
                  children: [
                    for (final p in daftar)
                      _KartuPeriode(periode: p, keKegiatan: widget.keKegiatan),
                  ],
                ),
              ],
            );
          },
        );
    return LayoutBuilder(
      builder: (context, batas) {
        final lebar = batas.maxWidth >= 760;
        return ListView(
          children: [
            if (lebar)
              // Susunan bento: cuaca di kiri, 4 pintasan di kanan.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 3, child: cuaca),
                    const SizedBox(width: 14),
                    Expanded(flex: 2, child: pintasan),
                  ],
                ),
              )
            else ...[
              cuaca,
              const SizedBox(height: 16),
              pintasan,
            ],
            const SizedBox(height: 24),
            musim,
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

class _KartuPeriode extends ConsumerWidget {
  final Periode periode;
  final VoidCallback keKegiatan;
  const _KartuPeriode({required this.periode, required this.keKegiatan});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final biayaAsync = ref.watch(biayaProvider(periode.id));
    final int totalSudah = biayaAsync.maybeWhen(
      data: (daftar) => daftar.fold<int>(0, (s, b) => s + b.jumlah),
      orElse: () => 0,
    );
    final int sisa = (periode.anggaran - totalSudah).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KartuMusim(
          namaTanaman: periode.labelKomoditas,
          namaLahan: periode.lahanNama,
          tanggalMulai: tanggalPanjang(periode.tanggalMulai),
          sisaAnggaran: sisa,
          anggaranAwal: periode.anggaran.toInt(),
          sewa: false,
          onLihat: keKegiatan,
          onCatat: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => FormBiaya(periode: periode)),
          ),
        ),
        if (periode.varietas.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 5, 4, 0),
            child: Text('Varietas: ${periode.varietas}', style: const TextStyle(fontSize: 12, color: Warna.kulit2)),
          ),
      ],
    );
  }
}

// ─── Kegiatan ─────────────────────────────────────────────────────────────────

class _Kegiatan extends ConsumerWidget {
  const _Kegiatan();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodeAsync = ref.watch(periodeBerjalanProvider);

    return periodeAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Data belum bisa dimuat.\n$e', style: const TextStyle(fontSize: 15, color: Warna.bahaya)),
      data: (daftar) {
        if (daftar.isEmpty) {
          return const Text('Belum ada musim berjalan.\nMulai musim dari halaman Lahan.', style: TextStyle(fontSize: 16, color: Warna.kulit2));
        }
        return ListView(
          children: [
            GridKartu(
              children: [
                for (final p in daftar)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabelBagian('${p.labelKomoditas}  ${p.lahanNama}'),
                      const SizedBox(height: 10),
                      LayarBiaya(periode: p),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

// ─── Catat ────────────────────────────────────────────────────────────────────

class _PilihCatat extends ConsumerWidget {
  const _PilihCatat();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodeAsync = ref.watch(periodeBerjalanProvider);

    return periodeAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Data belum bisa dimuat.\n$e', style: const TextStyle(fontSize: 15, color: Warna.bahaya)),
      data: (daftar) {
        if (daftar.isEmpty) {
          return const Text('Belum ada musim berjalan.\nMulai musim dari halaman Lahan.', style: TextStyle(fontSize: 16, color: Warna.kulit2));
        }
        return ListView(
          children: [
            GridKartu(
              lebarMinKartu: 380,
              children: [
                for (final p in daftar) _BlokCatatPeriode(periode: p),
              ],
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

class _BlokCatatPeriode extends ConsumerWidget {
  final Periode periode;
  const _BlokCatatPeriode({required this.periode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final biayaAsync = ref.watch(biayaProvider(periode.id));
    final int totalSudah = biayaAsync.maybeWhen(
      data: (daftar) => daftar.fold<int>(0, (s, b) => s + b.jumlah),
      orElse: () => 0,
    );
    final int sisa = (periode.anggaran - totalSudah).toInt();

    return BlokCatat(
      namaTanaman: periode.labelKomoditas,
      namaLahan: periode.lahanNama,
      sisaAnggaran: sisa,
      onBiaya: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => FormBiaya(periode: periode)),
      ),
      onPanen: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => FormPanen(periode: periode)),
      ),
    );
  }
}

// ─── Shortcut Beranda ─────────────────────────────────────────────────────────

class _ShortcutBeranda extends StatelessWidget {
  final IconData ikon;
  final String label;
  final VoidCallback onTap;

  const _ShortcutBeranda({
    required this.ikon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Warna.kabupaten),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Warna.daun.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(ikon, color: Warna.daun, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Warna.tinta,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Halaman Profil ───────────────────────────────────────────────────────────

class LayarProfil extends StatefulWidget {
  const LayarProfil({super.key});

  @override
  State<LayarProfil> createState() => _LayarProfilState();
}

class _LayarProfilState extends State<LayarProfil> {
  bool _gantiSandi = false;
  final _sandiLama = TextEditingController();
  final _sandiBaru = TextEditingController();
  bool _sibuk = false;
  String? _pesan;
  bool _pesanBerhasil = false;

  @override
  void dispose() {
    _sandiLama.dispose();
    _sandiBaru.dispose();
    super.dispose();
  }

  Future<void> _simpanSandi() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (_sandiLama.text.isEmpty || _sandiBaru.text.isEmpty) {
      setState(() { _pesan = 'Isi kata sandi lama dan baru.'; _pesanBerhasil = false; });
      return;
    }
    if (_sandiBaru.text.length < 6) {
      setState(() { _pesan = 'Kata sandi baru minimal 6 karakter.'; _pesanBerhasil = false; });
      return;
    }
    setState(() { _sibuk = true; _pesan = null; });
    try {
      final cred = EmailAuthProvider.credential(email: user.email!, password: _sandiLama.text);
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(_sandiBaru.text);
      if (mounted) {
        setState(() {
          _pesan = 'Kata sandi berhasil diubah.';
          _pesanBerhasil = true;
          _gantiSandi = false;
          _sandiLama.clear();
          _sandiBaru.clear();
        });
      }
    } on FirebaseAuthException catch (e) {
      String msg = 'Gagal mengubah kata sandi.';
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        msg = 'Kata sandi lama tidak benar.';
      } else if (e.code == 'network-request-failed') {
        msg = 'Tidak ada koneksi internet.';
      }
      if (mounted) {
        setState(() {
          _pesan = msg;
          _pesanBerhasil = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _sibuk = false);
      }
    }
  }

  Future<void> _konfirmasiKeluar() async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Warna.bahaya),
            child: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (keluar == true) await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final nama = (user?.displayName?.isNotEmpty ?? false) ? user!.displayName! : '-';
    final email = user?.email ?? '-';

    return Scaffold(
      backgroundColor: Warna.kulit,
      appBar: AppBar(
        title: const Text('Profil', style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Warna.kulit,
        foregroundColor: Warna.tinta,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Warna.kabupaten),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            LabelBagian('Akun'),
            const SizedBox(height: 10),
            _BarisProfil(label: 'Nama', nilai: nama),
            _BarisProfil(label: 'Email', nilai: email),

            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Warna.kabupaten)),
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 130,
                    child: Text('Total pendapatan', style: TextStyle(fontSize: 14, color: Warna.kulit2)),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Lihat rincian pendapatan di tab Laporan'),
                            duration: Duration(seconds: 3),
                          ),
                        );
                      },
                      child: Row(
                        children: const [
                          Text(
                            'Lihat di Laporan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Warna.daun,
                              decoration: TextDecoration.underline,
                              decorationColor: Warna.daun,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_rounded, size: 15, color: Warna.daun),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                LabelBagian('Kata Sandi'),
                TextButton(
                  onPressed: () => setState(() {
                    _gantiSandi = !_gantiSandi;
                    _pesan = null;
                    _sandiLama.clear();
                    _sandiBaru.clear();
                  }),
                  child: Text(
                    _gantiSandi ? 'Batal' : 'Ganti',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Warna.daun),
                  ),
                ),
              ],
            ),

            if (_pesan != null) ...[
              const SizedBox(height: 6),
              Text(_pesan!, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _pesanBerhasil ? Warna.daun : Warna.bahaya)),
            ],

            if (_gantiSandi) ...[
              const SizedBox(height: 10),
              _InputSandi(controller: _sandiLama, label: 'Kata sandi lama'),
              const SizedBox(height: 12),
              _InputSandi(controller: _sandiBaru, label: 'Kata sandi baru (min. 6)'),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                width: double.infinity,
                child: FilledButton(
                  onPressed: _sibuk ? null : _simpanSandi,
                  child: _sibuk
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                      : const Text('Simpan kata sandi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],

            const SizedBox(height: 32),

            LabelBagian('Tentang Aplikasi'),
            const SizedBox(height: 10),
            const _BarisProfil(label: 'Nama', nilai: 'TANIPINTAR'),
            const _BarisProfil(label: 'Deskripsi', nilai: 'Aplikasi pendamping pengelolaan usaha tani berbasis multiplatform untuk petani padi dan ubi jalar.'),
            const _BarisProfil(label: 'Platform', nilai: 'Web & Android'),
            const _BarisProfil(label: 'Versi', nilai: '1.0.0'),

            const SizedBox(height: 24),
            LabelBagian('Pembuat'),
            const SizedBox(height: 10),
            const _BarisProfil(label: 'Nama', nilai: 'Muhamad Rizki'),
            const _BarisProfil(label: 'Program Studi', nilai: 'Teknik Informatika'),
            const _BarisProfil(label: 'Mata Kuliah', nilai: 'Pemrograman Multiplatform'),

            const SizedBox(height: 24),
            LabelBagian('Teknologi'),
            const SizedBox(height: 10),
            const _BarisProfil(label: 'Framework', nilai: 'Flutter'),
            const _BarisProfil(label: 'Backend', nilai: 'Firebase (Auth + Firestore)'),
            const _BarisProfil(label: 'API Cuaca', nilai: 'Open-Meteo (open-meteo.com)'),

            const SizedBox(height: 32),
            Divider(color: Warna.kabupaten),
            const SizedBox(height: 16),

            SizedBox(
              height: 50,
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _konfirmasiKeluar,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Warna.bahaya,
                  side: const BorderSide(color: Warna.bahaya, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Keluar dari akun', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarisProfil extends StatelessWidget {
  final String label;
  final String nilai;
  const _BarisProfil({required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Warna.kabupaten))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(fontSize: 14, color: Warna.kulit2))),
          Expanded(
            child: Text(nilai, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Warna.tinta)),
          ),
        ],
      ),
    );
  }
}

class _InputSandi extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  const _InputSandi({required this.controller, required this.label});

  @override
  State<_InputSandi> createState() => _InputSandiState();
}

class _InputSandiState extends State<_InputSandi> {
  bool _lihat = false;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: !_lihat,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: const TextStyle(fontSize: 14),
        filled: true,
        fillColor: Warna.kertas,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Warna.kabupaten)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Warna.kabupaten)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Warna.daun, width: 2)),
        suffixIcon: TextButton(
          onPressed: () => setState(() => _lihat = !_lihat),
          child: Text(_lihat ? 'Sembunyikan' : 'Lihat', style: const TextStyle(fontSize: 13, color: Warna.daun)),
        ),
      ),
    );
  }
}