import 'dart:math';

import 'package:flutter/material.dart';

import 'bahasa.dart';
import 'main.dart';
import 'profil.dart';
import 'selamat.dart';

// Skrin pembuka beranimasi. App dimuatkan di belakangnya.
class Pembuka extends StatefulWidget {
  const Pembuka({super.key});

  @override
  State<Pembuka> createState() => _PembukaState();
}

class _PembukaState extends State<Pembuka> with TickerProviderStateMixin {
  late final AnimationController masuk = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3000));
  late final AnimationController putar = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200));
  bool pudar = false;
  bool selesai = false;
  bool mula = tetapan.sudahMula;
  bool tutup = tetapan.sudahMula;

  @override
  void initState() {
    super.initState();
    putar.repeat();
    masuk.forward().whenComplete(() {
      if (mounted) setState(() => pudar = true);
    });
  }

  @override
  void dispose() {
    masuk.dispose();
    putar.dispose();
    super.dispose();
  }

  Animation<double> _fasa(double mula, double tamat, Curve lengkung) =>
      CurvedAnimation(
          parent: masuk, curve: Interval(mula, tamat, curve: lengkung));

  Widget _naik(Animation<double> a, Widget anak) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position:
              Tween(begin: const Offset(0, 0.6), end: Offset.zero).animate(a),
          child: anak,
        ),
      );

  Widget _skrin() {
    final logo = _fasa(0.0, 0.45, Curves.elasticOut);
    final tajuk = _fasa(0.3, 0.55, Curves.easeOutCubic);
    final negeri = _fasa(0.42, 0.67, Curves.easeOutCubic);
    final bar = _fasa(0.1, 1.0, Curves.easeInOut);

    return Material(
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [hijau, hijauGelap],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 220,
                child: Stack(alignment: Alignment.center, children: [
                  AnimatedBuilder(
                    animation: putar,
                    builder: (context, _) => CustomPaint(
                      size: const Size(220, 220),
                      painter: Cincin(putar.value),
                    ),
                  ),
                  ScaleTransition(
                    scale: logo,
                    child: Container(
                      width: 140,
                      height: 140,
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Color(0x66D4AF37), blurRadius: 30),
                        ],
                      ),
                      child: Image.asset('assets/logo/logo_perlis.png'),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 32),
              _naik(
                tajuk,
                Text('Jabatan Pendakwaan Syariah'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 4),
              _naik(
                negeri,
                Text('Negeri Perlis'.tr,
                    style: const TextStyle(color: emas, fontSize: 18)),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: 220,
                child: AnimatedBuilder(
                  animation: bar,
                  builder: (context, _) => Column(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: bar.value,
                        minHeight: 6,
                        color: emas,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('${'Memuatkan'.tr}... ${(bar.value * 100).round()}%',
                        style: const TextStyle(color: Colors.white70)),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      const Rangka(),
      if (!tutup)
        Positioned.fill(
          child: IgnorePointer(
            ignoring: mula,
            child: AnimatedOpacity(
              opacity: mula ? 0 : 1,
              duration: const Duration(milliseconds: 500),
              onEnd: () => setState(() => tutup = true),
              child: SelamatDatang(
                  tampil: pudar,
                  mula: () {
                    setState(() => mula = true);
                    tetapan.sudahMula = true;
                    tetapan.simpan();
                  }),
            ),
          ),
        ),
      if (!selesai)
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: pudar ? 0 : 1,
            duration: const Duration(milliseconds: 500),
            onEnd: () {
              putar.stop();
              setState(() => selesai = true);
            },
            child: _skrin(),
          ),
        ),
    ]);
  }
}

// Dua lengkung emas yang berputar mengelilingi lambang.
class Cincin extends CustomPainter {
  Cincin(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final pusat = size.center(Offset.zero);
    final cat = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4
      ..color = emas;
    canvas.drawArc(Rect.fromCircle(center: pusat, radius: size.width / 2 - 6),
        t * 2 * pi, pi * 0.8, false, cat);
    cat
      ..strokeWidth = 2
      ..color = Colors.white54;
    canvas.drawArc(Rect.fromCircle(center: pusat, radius: size.width / 2 - 20),
        -t * 2 * pi, pi * 1.2, false, cat);
  }

  @override
  bool shouldRepaint(Cincin lama) => lama.t != t;
}
