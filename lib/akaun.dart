import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'bahasa.dart';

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

class HalamanLogMasuk extends StatefulWidget {
  const HalamanLogMasuk({super.key});

  @override
  State<HalamanLogMasuk> createState() => _HalamanLogMasukState();
}

class _HalamanLogMasukState extends State<HalamanLogMasuk> {
  final emel = TextEditingController();
  final kata = TextEditingController();
  bool daftar = false;
  bool sibuk = false;
  bool sorok = true;

  @override
  void dispose() {
    emel.dispose();
    kata.dispose();
    super.dispose();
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

  Future<void> _jalankan(Future<Object?> Function() kerja) async {
    setState(() => sibuk = true);
    try {
      await kerja();
      if (mounted) Navigator.pop(context);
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
  }

  void _hantar() {
    final e = emel.text.trim();
    final k = kata.text;
    if (e.isEmpty || k.isEmpty) {
      _papar('Isi emel dan kata laluan.');
      return;
    }
    final auth = FirebaseAuth.instance;
    _jalankan(() => daftar
        ? auth.createUserWithEmailAndPassword(email: e, password: k)
        : auth.signInWithEmailAndPassword(email: e, password: k));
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

  @override
  Widget build(BuildContext context) {
    final tajuk = (daftar ? 'Daftar akaun' : 'Log masuk').tr;
    return Scaffold(
      appBar: AppBar(title: Text(tajuk)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: emel,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: 'Emel'.tr,
              prefixIcon: const Icon(Icons.email),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: kata,
            obscureText: sorok,
            decoration: InputDecoration(
              labelText: 'Kata laluan'.tr,
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(sorok ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => sorok = !sorok),
              ),
              border: const OutlineInputBorder(),
            ),
          ),
          if (!daftar)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: sibuk ? null : _lupa,
                child: Text('Lupa kata laluan?'.tr),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: sibuk ? null : _hantar,
            child: Text(tajuk),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.account_circle),
            label: Text('Log masuk dengan Google'.tr),
            onPressed: sibuk
                ? null
                : () => _jalankan(logMasukGoogle),
          ),
          TextButton(
            onPressed: sibuk ? null : () => setState(() => daftar = !daftar),
            child: Text((daftar
                    ? 'Sudah ada akaun? Log masuk'
                    : 'Belum ada akaun? Daftar')
                .tr),
          ),
          if (sibuk) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
