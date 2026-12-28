import 'dart:math';

import 'package:flutter/material.dart';

import 'bahasa.dart';

const _gelap = Color(0xFF17132B);
const _ungu = Color(0xFF7B52C7);

// Halaman Selamat Datang bertema ungu dengan butang Mula.
class SelamatDatang extends StatefulWidget {
  const SelamatDatang({super.key, required this.tampil, required this.mula});

  // Benar apabila skrin loading sudah selesai.
  final bool tampil;
  final VoidCallback mula;

  @override
  State<SelamatDatang> createState() => _SelamatDatangState();
}

class _SelamatDatangState extends State<SelamatDatang>
    with TickerProviderStateMixin {
  late final AnimationController alir =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))
        ..repeat();
  late final AnimationController masuk = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didUpdateWidget(SelamatDatang lama) {
    super.didUpdateWidget(lama);
    if (widget.tampil && !lama.tampil) masuk.forward();
  }

  @override
  void dispose() {
    alir.dispose();
    masuk.dispose();
    super.dispose();
  }

  // Pudar masuk sambil naik, satu demi satu.
  Widget _naik(double mula, Widget anak) {
    final a = CurvedAnimation(
        parent: masuk,
        curve: Interval(mula, mula + 0.5, curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position:
            Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a),
        child: anak,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const tajuk = TextStyle(
        color: _gelap,
        fontSize: 28,
        height: 1.25,
        fontWeight: FontWeight.w800);
    return Material(
      color: Colors.white,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            stops: [0.0, 0.3, 0.7, 1.0],
            colors: [
              Color(0xFFF6DDF6),
              Colors.white,
              Colors.white,
              Color(0xFFE4E6FB),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            Expanded(
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _Bentuk(alir),
                ),
              ),
            ),
            _naik(
              0.0,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '${'Selamat'.tr} '),
                    TextSpan(
                        text: 'Datang'.tr,
                        style: const TextStyle(color: _ungu)),
                  ]),
                  textAlign: TextAlign.center,
                  style: tajuk,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _naik(
              0.2,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Aplikasi Pendakwaan Syariah Negeri Perlis'.tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.black45, fontSize: 16, height: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 36),
            _naik(
              0.4,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _gelap,
                      shadowColor: _ungu,
                      elevation: 6,
                    ),
                    onPressed: widget.mula,
                    child: Text('Mula'.tr,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ]),
        ),
      ),
    );
  }
}

// Bentuk lembut berwarna ungu, biru dan merah jambu yang sentiasa berubah.
class _Bentuk extends CustomPainter {
  _Bentuk(this.alir) : super(repaint: alir);
  final Animation<double> alir;

  void _tompok(Canvas canvas, Offset pusat, double jejari, double fasa,
      Color warna, double kabur) {
    final t = alir.value * 2 * pi + fasa;
    final laluan = Path();
    for (var i = 0; i <= 60; i++) {
      final a = i / 60 * 2 * pi;
      final r = jejari * (1 + 0.10 * sin(3 * a + t) + 0.07 * sin(2 * a - t));
      final titik = pusat + Offset(cos(a) * r, sin(a) * r * 0.9);
      i == 0
          ? laluan.moveTo(titik.dx, titik.dy)
          : laluan.lineTo(titik.dx, titik.dy);
    }
    canvas.drawPath(
      laluan..close(),
      Paint()
        ..color = warna
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, kabur),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = alir.value * 2 * pi;
    final j = min(size.width, size.height) * 0.34;
    final c = size.center(Offset(0, sin(t) * 10));

    _tompok(canvas, c + Offset(-j * 0.45, -j * 0.25 + cos(t) * 12), j * 0.7, 0,
        const Color(0xAAE59BE8), 28);
    _tompok(canvas, c + Offset(j * 0.25 + sin(t) * 16, -j * 0.35), j * 0.65,
        2.0, const Color(0xAA9FD0F5), 26);
    _tompok(canvas, c + Offset(sin(t + 1) * 10, j * 0.25), j * 0.85, 4.0,
        const Color(0xBB9B7BEA), 24);
    _tompok(canvas, c + Offset(size.width * 0.52, sin(t + 2) * 20), j * 0.45,
        1.0, const Color(0x889DB4F7), 22);

    // Garisan melengkung seperti bibir mangkuk kaca.
    final bibir = Path()
      ..moveTo(c.dx - j * 1.05, c.dy - j * 0.05)
      ..quadraticBezierTo(c.dx, c.dy + j * (0.55 + 0.12 * sin(t)),
          c.dx + j * 1.05, c.dy - j * 0.05);
    canvas.drawPath(
      bibir,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xCC8C66D9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
  }

  @override
  bool shouldRepaint(_Bentuk lama) => false;
}
