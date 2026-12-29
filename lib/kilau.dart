import 'dart:math';

import 'package:flutter/material.dart';

// Kad hijau dengan ombak yang mengalir dan kilauan yang melintas.
class KadBerkilau extends StatefulWidget {
  const KadBerkilau({super.key, required this.child});
  final Widget child;

  @override
  State<KadBerkilau> createState() => _KadBerkilauState();
}

class _KadBerkilauState extends State<KadBerkilau>
    with SingleTickerProviderStateMixin {
  late final AnimationController masa =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))
        ..repeat();

  @override
  void dispose() {
    masa.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _Latar(masa),
            foregroundPainter: _Kilau(masa),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Latar extends CustomPainter {
  _Latar(this.masa) : super(repaint: masa);
  final Animation<double> masa;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final kotak = Offset.zero & size;
    canvas.drawRect(
      kotak,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF0B5D3B), Color(0xFF06331F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(kotak),
    );

    // Bilangan pusingan mesti nombor bulat supaya gelungan tidak tersentak.
    void ombak(double aras, double tinggi, int laju, double fasa, Color warna) {
      final t = masa.value * 2 * pi * laju + fasa;
      final laluan = Path()..moveTo(0, h);
      for (double x = 0; x <= w + 6; x += 6) {
        laluan.lineTo(x, h * aras + sin(x / w * 2 * pi + t) * tinggi);
      }
      laluan
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(laluan, Paint()..color = warna);
    }

    ombak(0.62, 18, 1, 0, const Color(0x2634A86C));
    ombak(0.72, 14, -1, 2, const Color(0x22D4AF37));
    ombak(0.82, 12, 2, 4, const Color(0x3034A86C));
  }

  @override
  bool shouldRepaint(_Latar lama) => false;
}

class _Kilau extends CustomPainter {
  _Kilau(this.masa) : super(repaint: masa);
  final Animation<double> masa;

  @override
  void paint(Canvas canvas, Size size) {
    // Melintas pada separuh pertama, kemudian berehat.
    if (masa.value > 0.5) return;
    final v = Curves.easeInOut.transform(masa.value * 2);
    final x = -size.width + v * size.width * 3;
    final jalur = Rect.fromLTWH(x - 70, 0, 140, size.height);
    canvas.save();
    canvas.skew(-0.35, 0);
    canvas.drawRect(
      jalur.inflate(1),
      Paint()
        ..shader = const LinearGradient(colors: [
          Color(0x00FFFFFF),
          Color(0x30FFF3C4),
          Color(0x00FFFFFF),
        ]).createShader(jalur),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Kilau lama) => false;
}
