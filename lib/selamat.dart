import 'dart:math';

import 'package:flutter/material.dart';

import 'bahasa.dart';

// Halaman Selamat Datang dengan butang Mula.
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
      AnimationController(vsync: this, duration: const Duration(seconds: 8))
        ..repeat();
  late final AnimationController masuk = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800));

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
        curve: Interval(mula, mula + 0.4, curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position:
            Tween(begin: const Offset(0, 0.5), end: Offset.zero).animate(a),
        child: anak,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gelap = Color(0xFF1F1F1F);
    return Material(
      child: CustomPaint(
        painter: _Corak(alir),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(children: [
                _naik(0.0, AnimatedBuilder(
                  animation: alir,
                  builder: (context, anak) => Transform.translate(
                    offset: Offset(0, sin(alir.value * 4 * pi) * 8),
                    child: anak,
                  ),
                  child: Container(
                  width: 160,
                  height: 160,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset('assets/logo/logo_perlis.png'),
                  ),
                )),
                const SizedBox(height: 32),
                _naik(0.15, Text('Selamat Datang'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: gelap,
                        fontSize: 34,
                        fontWeight: FontWeight.bold))),
                const SizedBox(height: 10),
                _naik(0.3, Text('APLIKASI RUJUKAN PENDAKWAAN SYARIAH NEGERI PERLIS'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54))),
                const SizedBox(height: 48),
                _naik(0.45, SizedBox(
                  width: 240,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: gelap,
                      elevation: 3,
                    ),
                    onPressed: widget.mula,
                    child: Text('Mula'.tr,
                        style: const TextStyle(fontSize: 18)),
                  ),
                )),
                const SizedBox(height: 20),
                const Text('v1.2', style: TextStyle(color: Colors.black45)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// Latar kuning lembut dengan corak bentuk berlian.
class _Corak extends CustomPainter {
  _Corak(this.alir) : super(repaint: alir);
  final Animation<double> alir;

  void _gelombang(Canvas canvas, Size size, double aras, double tinggi,
      double fasa, Color warna) {
    final t = alir.value * 2 * pi + fasa;
    final laluan = Path()..moveTo(-40, -40);
    for (var x = -40.0; x <= size.width + 40; x += 12) {
      final y = size.height * aras +
          sin(x / size.width * 2 * pi + t) * tinggi +
          sin(x / size.width * 4 * pi - t * 2) * tinggi * 0.35;
      laluan.lineTo(x, y);
    }
    laluan
      ..lineTo(size.width + 40, -40)
      ..close();
    canvas.drawPath(
      laluan,
      Paint()
        ..color = warna
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final kawasan = Offset.zero & size;
    canvas.drawRect(
      kawasan,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFF6B93B), Color(0xFFFCE9A8), Color(0xFFF4F7F2)],
        ).createShader(kawasan),
    );
    final cat = Paint()..color = Colors.white.withValues(alpha: 0.18);
    const s = 90.0;
    for (var baris = 0; baris * s < size.height + s; baris++) {
      for (var lajur = 0; lajur * s < size.width + s; lajur++) {
        if ((baris * 3 + lajur * 5) % 4 != 0) continue;
        final x = lajur * s;
        final y = baris * s;
        canvas.drawPath(
          Path()
            ..moveTo(x, y - s * 0.7)
            ..lineTo(x + s * 0.7, y)
            ..lineTo(x, y + s * 0.7)
            ..lineTo(x - s * 0.7, y)
            ..close(),
          cat,
        );
      }
    }
    _gelombang(canvas, size, 0.27, 34, 0, const Color(0x550B5D3B));
    _gelombang(canvas, size, 0.21, 28, 2.1, const Color(0x66D4AF37));
    _gelombang(canvas, size, 0.14, 22, 4.2, const Color(0x777BC47F));
  }

  @override
  bool shouldRepaint(_Corak lama) => false;
}
