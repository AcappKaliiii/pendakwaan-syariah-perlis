import 'dart:math';

import 'package:flutter/material.dart';

import 'main.dart';

// Latar belakang: bintang lapan bucu yang terapung dan berpusing perlahan.
class LatarBergerak extends StatefulWidget {
  const LatarBergerak({super.key});

  @override
  State<LatarBergerak> createState() => _LatarBergerakState();
}

class _LatarBergerakState extends State<LatarBergerak>
    with SingleTickerProviderStateMixin {
  late final AnimationController gerak =
      AnimationController(vsync: this, duration: const Duration(seconds: 30))
        ..repeat();

  @override
  void dispose() {
    gerak.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _Bintang(gerak, gelap ? emas : hijau),
        ),
      ),
    );
  }
}

class _Bintang extends CustomPainter {
  _Bintang(this.gerak, this.warna) : super(repaint: gerak);
  final Animation<double> gerak;
  final Color warna;

  @override
  void paint(Canvas canvas, Size size) {
    final cat = Paint()..color = warna.withValues(alpha: 0.10);
    final t = gerak.value;
    for (var i = 0; i < 12; i++) {
      final jejari = 18.0 + (i * 13) % 34;
      final x = size.width * ((i * 0.37 + 0.08) % 1) +
          sin(t * 2 * pi + i) * 24;
      final tinggi = size.height + jejari * 2;
      // Naik ke atas, kemudian muncul semula dari bawah.
      final y = tinggi * ((i * 0.61 - t * (1 + i % 2)) % 1) - jejari;
      final sudut = t * 2 * pi * (i.isEven ? 1 : -1);
      final laluan = Path();
      for (var k = 0; k < 16; k++) {
        final r = k.isEven ? jejari : jejari * 0.72;
        final a = sudut + k * pi / 8;
        final px = x + cos(a) * r;
        final py = y + sin(a) * r;
        k == 0 ? laluan.moveTo(px, py) : laluan.lineTo(px, py);
      }
      canvas.drawPath(laluan..close(), cat);
    }
  }

  @override
  bool shouldRepaint(_Bintang lama) => lama.warna != warna;
}
