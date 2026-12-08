import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/tema.dart';

class LayarMasuk extends StatefulWidget {
  const LayarMasuk({super.key});

  @override
  State<LayarMasuk> createState() => _LayarMasukState();
}

class _LayarMasukState extends State<LayarMasuk> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _daftar = false;
  bool _sibuk = false;
  bool _lihatSandi = false;
  String? _pesan;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  String _terjemah(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Alamat email tidak benar. Contoh: budi@gmail.com';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah. Periksa lagi.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu pendek. Pakai minimal 6 huruf atau angka.';
      case 'network-request-failed':
        return 'Tidak ada sinyal internet. Coba lagi saat sinyal ada.';
      case 'too-many-requests':
        return 'Terlalu sering mencoba. Tunggu beberapa menit.';
      default:
        return 'Gagal (${e.code}). Coba lagi.';
    }
  }

  Future<void> _kirim() async {
    final email = _email.text.trim();
    final sandi = _sandi.text;
    final nama = _nama.text.trim();

    if (_daftar && nama.isEmpty) {
      setState(() => _pesan = 'Isi nama Bapak/Ibu dulu.');
      return;
    }
    if (email.isEmpty || sandi.isEmpty) {
      setState(() => _pesan = 'Isi email dan kata sandi dulu.');
      return;
    }

    setState(() {
      _sibuk = true;
      _pesan = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      if (_daftar) {
        final hasil = await auth.createUserWithEmailAndPassword(
          email: email,
          password: sandi,
        );
        await hasil.user?.updateDisplayName(nama);
      } else {
        await auth.signInWithEmailAndPassword(email: email, password: sandi);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _pesan = _terjemah(e));
    } catch (_) {
      if (mounted) setState(() => _pesan = 'Terjadi kesalahan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Warna.kulit,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Brand ───────────────────────────────────────
                  Row(
                    children: [
                      // Ikon daun kecil sebagai logo
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Warna.daun,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.eco_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'TANIPINTAR',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Warna.tinta,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // ── Judul form ───────────────────────────────────
                  Text(
                    _daftar ? 'Buat akun' : 'Selamat datang',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Warna.tinta,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _daftar
                        ? 'Daftarkan diri untuk mulai mencatat usaha tani.'
                        : 'Dari menanam hingga mengetahui keuntungan.',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Warna.kulit2,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Form ─────────────────────────────────────────
                  if (_daftar) ...[
                    _InputField(
                      controller: _nama,
                      label: 'Nama Bapak/Ibu',
                      kapitalisasi: TextCapitalization.words,
                    ),
                    const SizedBox(height: 12),
                  ],
                  _InputField(
                    controller: _email,
                    label: 'Email',
                    tipeKeyboard: TextInputType.emailAddress,
                    autokoreksi: false,
                  ),
                  const SizedBox(height: 12),
                  _InputField(
                    controller: _sandi,
                    label: 'Kata sandi (minimal 6)',
                    rahasiakan: !_lihatSandi,
                    onSubmit: (_) => _sibuk ? null : _kirim(),
                    suffikIcon: TextButton(
                      onPressed: () =>
                          setState(() => _lihatSandi = !_lihatSandi),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: Text(
                        _lihatSandi ? 'Sembunyikan' : 'Lihat',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Warna.daun,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  // ── Pesan error ──────────────────────────────────
                  if (_pesan != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Warna.bahaya.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Warna.bahaya.withValues(alpha: 0.3), width: 1),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              size: 16, color: Warna.bahaya),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _pesan!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Warna.bahaya,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // ── Tombol utama ─────────────────────────────────
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _sibuk ? null : _kirim,
                      child: _sibuk
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        _daftar ? 'Buat akun' : 'Masuk',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ── Toggle masuk/daftar ──────────────────────────
                  TextButton(
                    onPressed: _sibuk
                        ? null
                        : () => setState(() {
                      _daftar = !_daftar;
                      _pesan = null;
                    }),
                    child: Text(
                      _daftar
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Warna.daun,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Widget input field terpadu ─────────────────────────────────────────────

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType tipeKeyboard;
  final bool autokoreksi;
  final bool rahasiakan;
  final TextCapitalization kapitalisasi;
  final Widget? suffikIcon;
  final void Function(String)? onSubmit;

  const _InputField({
    required this.controller,
    required this.label,
    this.tipeKeyboard = TextInputType.text,
    this.autokoreksi = true,
    this.rahasiakan = false,
    this.kapitalisasi = TextCapitalization.none,
    this.suffikIcon,
    this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: tipeKeyboard,
      autocorrect: autokoreksi,
      obscureText: rahasiakan,
      textCapitalization: kapitalisasi,
      onSubmitted: onSubmit,
      style: const TextStyle(fontSize: 15, color: Warna.tinta),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 14, color: Warna.kulit2),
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
        suffixIcon: suffikIcon,
      ),
    );
  }
}