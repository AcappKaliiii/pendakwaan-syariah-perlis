import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'bahasa.dart';
import 'profil.dart';

// Log masuk Google terus dalam telefon, tanpa membuka browser.
Future<void>? _sedia;

Future<void> _sediakanGoogle() => _sedia ??= GoogleSignIn.instance.initialize(
      serverClientId:
          '894345623796-qc3cjoear1e57nam177o45gpegsj69qh.apps.googleusercontent.com',
    );

Future<UserCredential> logMasukGoogle() async {
  await _sediakanGoogle();
  final akaun = await GoogleSignIn.instance.authenticate();
  return FirebaseAuth.instance.signInWithCredential(
      GoogleAuthProvider.credential(idToken: akaun.authentication.idToken));
}

Future<void> logKeluar() async {
  await FirebaseAuth.instance.signOut();
  try {
    await _sediakanGoogle();
    await GoogleSignIn.instance.signOut();
  } catch (_) {
    // Bukan akaun Google: tiada apa perlu dibuat.
  }
}

const _hijauTua = Color(0xFF06331F);
const _hijau = Color(0xFF0B5D3B);
const _emas = Color(0xFFD4AF37);

class HalamanLogMasuk extends StatefulWidget {
  const HalamanLogMasuk({super.key});

  @override
  State<HalamanLogMasuk> createState() => _HalamanLogMasukState();
}

class _HalamanLogMasukState extends State<HalamanLogMasuk>
    with TickerProviderStateMixin {
  final nama = TextEditingController();
  final emel = TextEditingController();
  final kata = TextEditingController();
  final sahKata = TextEditingController();
  bool daftar = false;
  bool sibuk = false;
  bool sorok = true;

  late final AnimationController alir =
      AnimationController(vsync: this, duration: const Duration(seconds: 7))
        ..repeat();
  late final AnimationController masuk = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200))
    ..forward();
  late final AnimationController tukar = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void dispose() {
    for (final c in [nama, emel, kata, sahKata]) {
      c.dispose();
    }
    alir.dispose();
    masuk.dispose();
    tukar.dispose();
    super.dispose();
  }

  void _tukarMod() {
    FocusScope.of(context).unfocus();
    setState(() => daftar = !daftar);
    daftar ? tukar.forward() : tukar.reverse();
  }

  void _papar(String mesej) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mesej.tr)));
  }

  String _ralat(String kod) {
    switch (kod) {
      case 'invalid-email':
        return 'Emel tidak sah.';
      case 'email-already-in-use':
        return 'Emel ini sudah didaftarkan.';
      case 'weak-password':
        return 'Kata laluan mesti sekurang-kurangnya 6 aksara.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Emel atau kata laluan salah.';
      case 'network-request-failed':
        return 'Tiada sambungan internet.';
      default:
        return 'Gagal. Sila cuba lagi.';
    }
  }

  Future<bool> _jalankan(Future<Object?> Function() kerja) async {
    setState(() => sibuk = true);
    try {
      await kerja();
      if (mounted) Navigator.pop(context);
      return true;
    } on FirebaseAuthException catch (e) {
      if (mounted) _papar(_ralat(e.code));
    } on GoogleSignInException catch (e) {
      if (mounted && e.code != GoogleSignInExceptionCode.canceled) {
        _papar('${'Gagal. Sila cuba lagi.'.tr} (${e.code.name})');
      }
    } catch (_) {
      if (mounted) _papar('Gagal. Sila cuba lagi.');
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
    return false;
  }

  Future<void> _hantar() async {
    final e = emel.text.trim();
    final k = kata.text;
    final n = nama.text.trim();
    if (e.isEmpty || k.isEmpty || (daftar && n.isEmpty)) {
      _papar('Isi semua ruangan.');
      return;
    }
    final auth = FirebaseAuth.instance;
    if (!daftar) {
      await _jalankan(
          () => auth.signInWithEmailAndPassword(email: e, password: k));
      return;
    }
    if (k != sahKata.text) {
      _papar('Kata laluan tidak sepadan.');
      return;
    }
    final namaLama = tetapan.nama;
    tetapan.nama = n;
    final berjaya = await _jalankan(() async {
      final hasil =
          await auth.createUserWithEmailAndPassword(email: e, password: k);
      await hasil.user?.updateDisplayName(n);
      return hasil;
    });
    if (!berjaya) tetapan.nama = namaLama;
  }

  Future<void> _lupa() async {
    final e = emel.text.trim();
    if (e.isEmpty) {
      _papar('Taip emel anda dahulu.');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: e);
      if (mounted) {
        _papar('Jika emel berdaftar, pautan telah dihantar. Semak juga spam.');
      }
    } on FirebaseAuthException catch (ex) {
      if (mounted) _papar(_ralat(ex.code));
    }
  }

  // Ruangan muncul satu demi satu dari bawah.
  Widget _naik(int urutan, Widget anak) {
    final mula = 0.35 + urutan * 0.07;
    final a = CurvedAnimation(
        parent: masuk,
        curve: Interval(mula, min(1.0, mula + 0.4), curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position:
            Tween(begin: const Offset(0, 0.5), end: Offset.zero).animate(a),
        child: anak,
      ),
    );
  }

  Widget _ruang(TextEditingController c, String label, IconData ikon,
      {bool rahsia = false, TextInputType? jenis}) {
    return TextField(
      controller: c,
      keyboardType: jenis,
      autocorrect: false,
      obscureText: rahsia && sorok,
      decoration: InputDecoration(
        hintText: label.tr,
        prefixIcon: Icon(ikon, color: _hijau),
        suffixIcon: rahsia
            ? IconButton(
                icon: Icon(sorok ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => sorok = !sorok),
              )
            : null,
        enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFDDE5DF))),
        focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: _hijau, width: 2)),
      ),
    );
  }

  Widget _kepala() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 70),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        transitionBuilder: (anak, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(begin: const Offset(-0.15, 0), end: Offset.zero)
                .animate(a),
            child: anak,
          ),
        ),
        child: SizedBox(
          key: ValueKey(daftar),
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text((daftar ? 'Cipta Akaun Baharu' : 'Selamat Kembali').tr,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.15,
                      fontWeight: FontWeight.w300)),
              const SizedBox(height: 8),
              Text(
                  (daftar
                          ? 'Daftar untuk simpan senarai download anda.'
                          : 'Sambung dari tempat anda berhenti.')
                      .tr,
                  style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _borang() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (daftar) _ruang(nama, 'Nama penuh', Icons.person),
            _naik(
                0,
                _ruang(emel, 'Emel', Icons.email,
                    jenis: TextInputType.emailAddress)),
            _naik(1, _ruang(kata, 'Kata laluan', Icons.lock, rahsia: true)),
            if (daftar)
              _ruang(sahKata, 'Sahkan kata laluan', Icons.verified_user,
                  rahsia: true),
            if (!daftar)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: sibuk ? null : _lupa,
                  child: Text('Lupa kata laluan?'.tr),
                ),
              ),
            const SizedBox(height: 14),
            _naik(
              2,
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient:
                      const LinearGradient(colors: [_hijauTua, _hijau]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x550B5D3B),
                        blurRadius: 14,
                        offset: Offset(0, 6)),
                  ],
                ),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: sibuk ? null : _hantar,
                  child: sibuk
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: _emas),
                        )
                      : Text((daftar ? 'Daftar akaun' : 'Log masuk').tr,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _naik(
              3,
              Row(children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text('atau teruskan dengan'.tr,
                      style: const TextStyle(color: Colors.black45)),
                ),
                const Expanded(child: Divider()),
              ]),
            ),
            const SizedBox(height: 14),
            _naik(
              4,
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.account_circle),
                label: Text('Log masuk dengan Google'.tr),
                onPressed: sibuk ? null : () => _jalankan(logMasukGoogle),
              ),
            ),
            const SizedBox(height: 10),
            _naik(
              5,
              TextButton(
                onPressed: sibuk ? null : _tukarMod,
                child: Text((daftar
                        ? 'Sudah ada akaun? Log masuk'
                        : 'Belum ada akaun? Daftar')
                    .tr),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(colorSchemeSeed: _hijau, brightness: Brightness.light),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
        backgroundColor: Colors.white,
        body: LayoutBuilder(
          builder: (context, ruang) => SingleChildScrollView(
            child: Column(children: [
              AnimatedBuilder(
                animation: Listenable.merge([masuk, tukar]),
                builder: (context, anak) {
                  // Bermula penuh satu skrin, kemudian mengecut ke atas.
                  final buka = const Interval(0.1, 0.75,
                          curve: Curves.easeInOutCubic)
                      .transform(masuk.value);
                  final v = Curves.easeInOutCubic.transform(tukar.value);
                  final sasaran = max(280.0, ruang.maxHeight * 0.40) - 40 * v;
                  return SizedBox(
                    height: lerpDouble(ruang.maxHeight, sasaran, buka),
                    child: anak,
                  );
                },
                child: Stack(fit: StackFit.expand, children: [
                  RepaintBoundary(
                    child: CustomPaint(painter: _Ombak(alir, tukar)),
                  ),
                  Align(alignment: Alignment.bottomLeft, child: _kepala()),
                  Align(
                    alignment: Alignment.topRight,
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6, right: 20),
                        child: Image.asset('assets/logo/logo_perlis.png',
                            height: 44),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topLeft,
                    child: SafeArea(
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                            foregroundColor: Colors.white),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        label: Text('Kembali'.tr),
                      ),
                    ),
                  ),
                ]),
              ),
              _borang(),
            ]),
          ),
        ),
      ),
      ),
    );
  }
}

// Jalur ombak hijau dan emas yang mengalir, dengan tepi putih di bawah.
class _Ombak extends CustomPainter {
  _Ombak(this.alir, this.tukar) : super(repaint: Listenable.merge([alir, tukar]));
  final Animation<double> alir;
  final Animation<double> tukar;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = alir.value * 2 * pi;
    // 0 = log masuk, 1 = daftar: ombak menjadi lebih condong.
    final v = Curves.easeInOutCubic.transform(tukar.value);
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = _hijauTua);

    void jalur(double aras, double fasa, Color warna) {
      final a = sin(t + fasa) * 14;
      final b = cos(t + fasa) * 18;
      final y = h * aras;
      canvas.drawPath(
        Path()
          ..moveTo(0, y - h * 0.12 * v + a)
          ..cubicTo(w * 0.28, y - 60 + b, w * 0.55, y + 55 - a,
              w, y - 45 + h * 0.28 * v + b)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = warna,
      );
    }

    jalur(0.22, 0, const Color(0xCC7BC47F));
    jalur(0.30, 1.6, const Color(0xCCD4AF37));
    jalur(0.38, 3.1, _hijau);
    jalur(0.52, 4.4, const Color(0xE6084A2E));

    final tepi = sin(t) * 8;
    canvas.drawPath(
      Path()
        ..moveTo(0, h - 46 + tepi)
        ..cubicTo(w * 0.3, h - 2, w * 0.6, h - 70 - tepi, w, h - 30)
        ..lineTo(w, h + 1)
        ..lineTo(0, h + 1)
        ..close(),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_Ombak lama) => false;
}
