import 'dart:math';

import 'package:flutter/material.dart';

import 'bahasa.dart';

const _gelap = Color(0xFF06331F);
const _hijau = Color(0xFF0B5D3B);

// Halaman Selamat Datang bertema hijau dengan butang Mula.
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
  late final AnimationController keluar = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didUpdateWidget(SelamatDatang lama) {
    super.didUpdateWidget(lama);
    if (widget.tampil && !lama.tampil) masuk.forward();
  }

  @override
  void dispose() {
    alir.dispose();
    masuk.dispose();
    keluar.dispose();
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

  // Bulatan mengembang dahulu, barulah masuk ke halaman utama.
  Future<void> _tekanMula() async {
    if (keluar.isAnimating || keluar.isCompleted) return;
    await keluar.forward();
    widget.mula();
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
      child: Stack(fit: StackFit.expand, children: [
        Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            stops: [0.0, 0.3, 0.7, 1.0],
            colors: [
              Color(0xFFDDEFE1),
              Colors.white,
              Colors.white,
              Color(0xFFF6EFD3),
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
                child: AnimatedBuilder(
                  animation: alir,
                  builder: (context, anak) {
                    final x = (alir.value * 2 % 1) * 4 - 2;
                    return ShaderMask(
                      blendMode: BlendMode.srcATop,
                      shaderCallback: (kotak) => LinearGradient(
                        begin: Alignment(x - 0.6, -0.3),
                        end: Alignment(x + 0.6, 0.3),
                        colors: const [
                          Color(0x00FFFFFF),
                          Color(0xCCF3D36B),
                          Color(0x00FFFFFF),
                        ],
                      ).createShader(kotak),
                      child: anak,
                    );
                  },
                  child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '${'Selamat'.tr} '),
                    TextSpan(
                        text: 'Datang'.tr,
                        style: const TextStyle(color: _hijau)),
                  ]),
                  textAlign: TextAlign.center,
                  style: tajuk,
                ),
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
                child: AnimatedBuilder(
                  animation: alir,
                  builder: (context, anak) {
                    final denyut = (sin(alir.value * 8 * pi) + 1) / 2;
                    return Container(
                      width: double.infinity,
                      height: 54,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFD4AF37)
                                .withValues(alpha: 0.25 + denyut * 0.3),
                            blurRadius: 12 + denyut * 18,
                            spreadRadius: denyut * 3,
                          ),
                        ],
                      ),
                      child: anak,
                    );
                  },
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _gelap,
                      side: const BorderSide(color: Color(0xFFD4AF37)),
                    ),
                    onPressed: _tekanMula,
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
        IgnorePointer(
          child: CustomPaint(painter: _Kembang(keluar)),
        ),
      ]),
    );
  }
}

class _Kembang extends CustomPainter {
  _Kembang(this.a) : super(repaint: a);
  final Animation<double> a;

  @override
  void paint(Canvas canvas, Size size) {
    if (a.value == 0) return;
    final v = Curves.easeInOutCubic.transform(a.value);
    final pusat = Offset(size.width / 2, size.height - 90);
    final penuh = size.height * 1.3;
    canvas.drawCircle(pusat, penuh * v, Paint()..color = _hijau);
    canvas.drawCircle(
      pusat,
      penuh * v,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = const Color(0xFFD4AF37),
    );
  }

  @override
  bool shouldRepaint(_Kembang lama) => false;
}

// Bentuk lembut berwarna hijau dan emas yang sentiasa berubah.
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
        const Color(0xAA8FD3A8), 28);
    _tompok(canvas, c + Offset(j * 0.25 + sin(t) * 16, -j * 0.35), j * 0.65,
        2.0, const Color(0xAAE9D27A), 26);
    _tompok(canvas, c + Offset(sin(t + 1) * 10, j * 0.25), j * 0.85, 4.0,
        const Color(0xBB2E8B62), 24);
    _tompok(canvas, c + Offset(size.width * 0.52, sin(t + 2) * 20), j * 0.45,
        1.0, const Color(0x88D4AF37), 22);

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
        ..color = const Color(0xCC0B5D3B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Dua cincin cahaya emas berpusing bertentangan arah.
    for (var i = 0; i < 2; i++) {
      final kotak = Rect.fromCircle(center: c, radius: j * (1.25 + i * 0.22));
      final pusing = t * (i == 0 ? 1 : -1);
      canvas.drawArc(
        kotak,
        0,
        2 * pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 - i
          ..shader = SweepGradient(
            transform: GradientRotation(pusing),
            colors: const [
              Color(0x00D4AF37),
              Color(0xFFD4AF37),
              Color(0x00D4AF37),
              Color(0x000B5D3B),
              Color(0x990B5D3B),
              Color(0x000B5D3B),
            ],
          ).createShader(kotak),
      );
    }

    // Partikel emas yang mengorbit dan berkelip.
    for (var i = 0; i < 26; i++) {
      final sudut = i * 2.4 + t * (i.isEven ? 1 : -1);
      final jarak = j * (0.9 + (i * 7 % 11) / 14);
      final titik = c + Offset(cos(sudut) * jarak, sin(sudut) * jarak * 0.85);
      final kelip = (sin(t * 3 + i * 1.7) + 1) / 2;
      final r = 1.5 + (i % 3) + kelip * 1.5;
      final warna = const Color(0xFFD4AF37).withValues(alpha: 0.3 + kelip * 0.7);
      canvas.drawCircle(titik, r, Paint()..color = warna);
      if (i % 5 == 0) {
        final garis = Paint()
          ..color = warna
          ..strokeWidth = 1;
        canvas.drawLine(titik - Offset(r * 3, 0), titik + Offset(r * 3, 0), garis);
        canvas.drawLine(titik - Offset(0, r * 3), titik + Offset(0, r * 3), garis);
      }
    }
  }

  @override
  bool shouldRepaint(_Bentuk lama) => false;
}
