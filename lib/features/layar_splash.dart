import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/tema.dart';

class LayarSplash extends StatefulWidget {
  final VoidCallback selesai;
  const LayarSplash({super.key, required this.selesai});

  @override
  State<LayarSplash> createState() => _LayarSplashState();
}

class _LayarSplashState extends State<LayarSplash>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeIn;
  late Animation<double> _slideUp;
  late Animation<double> _padi;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    _fadeIn = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );

    _slideUp = Tween<double>(begin: 32, end: 0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );

    _padi = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.15, 0.75, curve: Curves.easeInOut),
    );

    _ctrl.forward();

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) widget.selesai();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Warna.hutan,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return Stack(
            children: [
              // Latar ilustrasi padi
              Positioned.fill(
                child: CustomPaint(
                  painter: _PadiPainter(progress: _padi.value),
                ),
              ),

              // Konten tengah
              Center(
                child: Opacity(
                  opacity: _fadeIn.value,
                  child: Transform.translate(
                    offset: Offset(0, _slideUp.value),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo / ikon
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Warna.tunas.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.grass_rounded,
                            size: 44,
                            color: Warna.tunas,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Nama aplikasi
                        const Text(
                          'TANIPINTAR',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 3,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Tagline
                        Text(
                          'Dari menanam hingga mengetahui keuntungan',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.65),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Versi / watermark bawah
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: _fadeIn.value * 0.5,
                  child: Text(
                    'v1.0',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.4),
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Lukisan batang padi yang tumbuh seiring animasi.
class _PadiPainter extends CustomPainter {
  final double progress;
  _PadiPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Warna.daun.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final rng = math.Random(42);

    // Gambar sejumlah batang padi
    for (var i = 0; i < 18; i++) {
      final x = size.width * (i / 17.0);
      final tinggiMaks = size.height * (0.3 + rng.nextDouble() * 0.25);
      final tinggi = tinggiMaks * progress;
      final baseY = size.height * 0.92;

      // Batang utama
      final path = Path();
      path.moveTo(x, baseY);

      // Sedikit lengkung
      final ctrl = Offset(
        x + (rng.nextDouble() - 0.5) * 20,
        baseY - tinggi * 0.5,
      );
      path.quadraticBezierTo(ctrl.dx, ctrl.dy, x, baseY - tinggi);
      canvas.drawPath(path, paint);

      // Bulir di ujung
      if (progress > 0.5) {
        final bulirOpacity = ((progress - 0.5) / 0.5).clamp(0.0, 1.0);
        final bulirPaint = Paint()
          ..color = Warna.emas.withValues(alpha: 0.22 * bulirOpacity)
          ..style = PaintingStyle.fill;

        canvas.drawCircle(
          Offset(x, baseY - tinggi),
          3.5 * bulirOpacity,
          bulirPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PadiPainter old) => old.progress != progress;
}