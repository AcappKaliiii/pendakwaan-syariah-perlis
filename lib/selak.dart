import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

bool _sedangSelak = false;
AudioPlayer? _pemain;

// Bunyi kertas. Tidak menghentikan muzik yang sedang dimainkan.
Future<void> _bunyiKertas() async {
  try {
    var pemain = _pemain;
    if (pemain == null) {
      pemain = AudioPlayer();
      await pemain.setAudioContext(
          AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
              .build());
      _pemain = pemain;
    }
    await pemain.stop();
    await pemain.play(AssetSource('bunyi/selak.wav'));
  } catch (_) {
    // Tiada bunyi pun animasi tetap berjalan.
  }
}

// Helaian hijau menutup skrin seperti muka surat buku, halaman ditukar di
// belakangnya, kemudian helaian diselak semula.
void selakBuku(BuildContext context, VoidCallback tukar) {
  if (_sedangSelak) return;
  _sedangSelak = true;
  _bunyiKertas();
  late final OverlayEntry helaian;
  helaian = OverlayEntry(
    builder: (_) => _Helaian(
      tukar: tukar,
      siap: () {
        _sedangSelak = false;
        helaian.remove();
      },
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(helaian);
}

class _Helaian extends StatefulWidget {
  const _Helaian({required this.tukar, required this.siap});
  final VoidCallback tukar;
  final VoidCallback siap;

  @override
  State<_Helaian> createState() => _HelaianState();
}

class _HelaianState extends State<_Helaian>
    with SingleTickerProviderStateMixin {
  // preserve: tetap dimainkan walaupun animasi telefon dimatikan.
  late final AnimationController masa = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
      animationBehavior: AnimationBehavior.preserve);
  bool sudahTukar = false;

  @override
  void initState() {
    super.initState();
    masa.addListener(() {
      if (!sudahTukar && masa.value >= 0.45) {
        sudahTukar = true;
        widget.tukar();
      }
    });
    masa.forward().whenComplete(widget.siap);
  }

  @override
  void dispose() {
    masa.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      child: CustomPaint(size: Size.infinite, painter: _Kertas(masa)),
    );
  }
}

// Helaian kertas yang melengkung semasa diselak.
class _Kertas extends CustomPainter {
  _Kertas(this.masa) : super(repaint: masa);
  final Animation<double> masa;

  @override
  void paint(Canvas canvas, Size size) {
    final lebar = size.width;
    final tinggi = size.height;
    // Ruang tempatan: paksi x dari bucu kanan atas ke bucu kiri bawah.
    final w = sqrt(lebar * lebar + tinggi * tinggi);
    final h = 2 * lebar * tinggi / w;
    final lokal = Matrix4.translationValues(lebar / 2, tinggi / 2, 0)
      ..multiply(Matrix4.rotationZ(atan2(tinggi, -lebar)))
      ..multiply(Matrix4.translationValues(-w / 2, -h / 2, 0));
    final t = masa.value;
    // p: 0 = helaian menutup penuh, 1 = sudah diselak habis.
    final double p;
    if (t < 0.42) {
      p = 1 - Curves.easeInOutCubic.transform(t / 0.42);
    } else if (t < 0.5) {
      p = 0;
    } else {
      p = Curves.easeInOutCubic.transform((t - 0.5) / 0.5);
    }

    final s = sin(pi * p);
    final xb = w - p * w * 1.5; // lipatan di bawah
    final xt = xb + w * 0.16 * s; // lipatan di atas
    final f = w * 0.24 * sin(pi * min(p, 0.93)); // lebar lengkung

    void lipat(Path laluan) => laluan.cubicTo(xt + w * 0.03 * s, h * 0.3,
        xb + (xt - xb) * 0.75 + w * 0.07 * s, h * 0.68, xb, h);

    final muka = Path()
      ..moveTo(-60, -60)
      ..lineTo(xt, -60)
      ..lineTo(xt, 0);
    lipat(muka);
    muka
      ..lineTo(xb, h + 60)
      ..lineTo(-60, h + 60)
      ..close();

    canvas.save();
    canvas.clipPath(muka.transform(lokal.storage));
    final penuh = Offset.zero & size;
    canvas.drawRect(
      penuh,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF031F12), Color(0xFF0B5D3B), Color(0xFF08472D)],
          stops: [0, 0.55, 1],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ).createShader(penuh),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(penuh.deflate(18), const Radius.circular(12)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFD4AF37),
    );
    final ikon = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(Icons.menu_book.codePoint),
        style: TextStyle(
            fontSize: 80,
            fontFamily: Icons.menu_book.fontFamily,
            color: const Color(0xFFD4AF37)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    ikon.paint(canvas, Offset((lebar - ikon.width) / 2, (tinggi - ikon.height) / 2));
    if (f > 1) {
      canvas.transform(lokal.storage);
      final x = min(xb, xt);
      final gelap = Rect.fromLTRB(x - w * 0.14, 0, x + w * 0.1, h);
      canvas.drawRect(
        Rect.fromLTRB(x - w * 0.14, -60, w + 60, h + 60),
        Paint()
          ..shader = const LinearGradient(
                  colors: [Color(0x00000000), Color(0x99000000)])
              .createShader(gelap),
      );
    }
    canvas.restore();
    if (f <= 1) return;

    // Belakang kertas yang tergulung.
    canvas.save();
    canvas.transform(lokal.storage);
    final gulung = Path()..moveTo(xt, 0);
    lipat(gulung);
    gulung
      ..quadraticBezierTo(xb + f * 0.55, h - f * 0.12, xb + f, h - f * 0.55)
      ..cubicTo(xb + (xt - xb) * 0.6 + f * 1.25, h * 0.62, xt + f * 0.75,
          h * 0.28, xt + f * 0.45, 0)
      ..close();
    canvas.drawPath(
      gulung.shift(const Offset(14, 0)),
      Paint()
        ..color = const Color(0x88000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    final a = (xt + xb) / 2;
    canvas.drawPath(
      gulung,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF0D4A31),
            Color(0xFF3F9A6C),
            Color(0xFFD9F0DF),
            Color(0xFF6FB58C),
            Color(0xFF2D7A54),
          ],
          stops: [0, 0.22, 0.42, 0.72, 1],
        ).createShader(Rect.fromLTRB(a, 0, a + f * 1.1, h)),
    );
    canvas.drawPath(
      gulung,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFD4AF37),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Kertas lama) => false;
}
