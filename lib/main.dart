import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'features/layar_splash.dart';
import 'core/notifikasi_ui.dart';
import 'core/tema.dart';
import 'features/layar_masuk.dart';
import 'features/rangka.dart';
import 'firebase_options.dart';
import 'screens/layar_pengingat.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotifikasiService.init();
  await initializeDateFormatting('id', null);
  runApp(const ProviderScope(child: TaniPintarApp()));
}

class TaniPintarApp extends StatelessWidget {
  const TaniPintarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TANIPINTAR',
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      darkTheme: buatTemaGelap(),
      themeMode: ThemeMode.light,

      // ── Locale Indonesia ──────────────────────────────────────
      locale: const Locale('id', 'ID'),
      supportedLocales: const [
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // ──────────────────────────────────────────────────────────

      // Batasi lebar tampilan di layar lebar (browser desktop).
      builder: (context, child) =>
          _BatasLebar(child: child ?? const SizedBox.shrink()),

      home: _AppRoot(),
    );
  }
}

/// Di layar lebar, tampilan dipusatkan dalam satu kolom selebar [lebarMaks]
/// agar kartu, tombol, dan navbar tidak melebar tak wajar. Di HP lebar
/// kolom mengikuti layar, jadi tampilan Android tidak berubah.
/// Susunan widget dibuat sama di semua lebar supaya posisi halaman
/// tidak ter-reset saat jendela browser diubah ukurannya.
class _BatasLebar extends StatelessWidget {
  static const double lebarMaks = 520;
  final Widget child;
  const _BatasLebar({required this.child});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final lebar = mq.size.width > lebarMaks ? lebarMaks : mq.size.width;
    final layarLebar = mq.size.width > lebarMaks;

    return ColoredBox(
      color: Warna.kertas,
      child: Center(
        child: SizedBox(
          width: lebar,
          height: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: layarLebar
                  ? const Border.symmetric(
                      vertical: BorderSide(color: Warna.kabupaten),
                    )
                  : null,
            ),
            child: MediaQuery(
              data: mq.copyWith(size: Size(lebar, mq.size.height)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Menyalakan Firebase, lalu memilih layar: Masuk (belum login) atau Rangka (sudah login).
class Gerbang extends StatefulWidget {
  const Gerbang({super.key});

  @override
  State<Gerbang> createState() => _GerbangState();
}

class _GerbangState extends State<Gerbang> {
  late Future<FirebaseApp> _siap = _mulai();

  Future<FirebaseApp> _mulai() async {
    final app = await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 60));
    // Simpan cache lokal agar data yang belum terkirim tidak hilang saat offline/refresh.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    return app;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FirebaseApp>(
      future: _siap,
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Belum bisa tersambung',
                      style: TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Periksa sinyal internet, lalu coba lagi.',
                      style: TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: FilledButton(
                        onPressed: () =>
                            setState(() => _siap = _mulai()),
                        child: const Text(
                          'Coba lagi',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        if (snap.connectionState != ConnectionState.done) {
          return const _Memuat();
        }
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, auth) {
            if (auth.connectionState == ConnectionState.waiting) {
              return const _Memuat();
            }
            return auth.data == null
                ? const LayarMasuk()
                : const Rangka();
          },
        );
      },
    );
  }
}

class _Memuat extends StatelessWidget {
  const _Memuat();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
        body: Center(child: CircularProgressIndicator()));
  }
}

class _AppRoot extends StatefulWidget {
  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  bool _splashSelesai = false;

  @override
  Widget build(BuildContext context) {
    if (!_splashSelesai) {
      return LayarSplash(
        selesai: () => setState(() => _splashSelesai = true),
      );
    }
    return const Gerbang();
  }
}