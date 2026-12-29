import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'akaun.dart';
import 'bahasa.dart';
import 'main.dart';

// Tetapan dan rekod download, disimpan dalam telefon.
class Tetapan extends ChangeNotifier {
  bool gelap = false;
  bool sudahMula = false; // Benar selepas butang Mula ditekan.
  double saizTulisan = 1.0;
  String nama = '';
  String jawatan = '';
  // Maklumat tambahan profil: umur dan bio.
  Map<String, String> info = {};

  // Gambar profil (teks base64 dalam info['gambar']).
  String? _teksGambar;
  Uint8List? _baitGambar;
  Uint8List? get gambar {
    final teks = info['gambar'];
    if (teks != _teksGambar) {
      _teksGambar = teks;
      try {
        _baitGambar = teks == null ? null : base64Decode(teks);
      } on FormatException {
        _baitGambar = null;
      }
    }
    return _baitGambar;
  }
  String bahasa = 'ms';
  // laluan PDF -> kod versi fail
  Map<String, String> download = {};

  // Akaun yang memiliki data di atas ('' = belum log masuk).
  String pemilikData = '';
  String emel = '';
  bool selaras = false;

  DocumentReference<Map<String, dynamic>> _dokumen(String uid) =>
      FirebaseFirestore.instance.collection('users').doc(uid);

  // Dipanggil setiap kali pengguna log masuk atau log keluar.
  Future<void> tukarPengguna(User? u) async {
    selaras = false;
    emel = u?.email ?? '';
    if (u == null) {
      if (pemilikData.isNotEmpty) {
        pemilikData = '';
        nama = '';
        jawatan = '';
        info = {};
        download = {};
      }
      await simpan();
      return;
    }
    notifyListeners();
    try {
      final d = (await _dokumen(u.uid).get()).data();
      if (FirebaseAuth.instance.currentUser?.uid != u.uid) return;
      final sama = pemilikData == u.uid;
      if (!sama && pemilikData.isNotEmpty) {
        nama = '';
        jawatan = '';
        info = {};
        download = {};
      }
      if (d != null) {
        final awan = Map<String, String>.from(d['download'] as Map? ?? {});
        download = sama ? awan : {...download, ...awan};
        nama = d['nama'] as String? ?? nama;
        jawatan = d['jawatan'] as String? ?? jawatan;
        if (d['info'] != null) {
          info = Map<String, String>.from(d['info'] as Map);
        }
      }
      if (nama.isEmpty) nama = u.displayName ?? '';
      pemilikData = u.uid;
      selaras = true;
      await simpan(awan: true);
    } catch (_) {
      // Tiada internet atau pangkalan data belum sedia: guna data telefon.
      notifyListeners();
    }
  }

  Future<File> _fail() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/tetapan.json');
  }

  Future<void> muat() async {
    try {
      final f = await _fail();
      if (!await f.exists()) return;
      final d = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      gelap = d['gelap'] as bool? ?? false;
      sudahMula = d['sudahMula'] as bool? ?? false;
      saizTulisan = (d['saiz'] as num? ?? 1).toDouble();
      nama = d['nama'] as String? ?? '';
      jawatan = d['jawatan'] as String? ?? '';
      info = Map<String, String>.from(d['info'] as Map? ?? {});
      bahasa = d['bahasa'] as String? ?? 'ms';
      pemilikData = d['pemilik'] as String? ?? '';
      download = Map<String, String>.from(d['download'] as Map? ?? {});
    } catch (_) {
      // Fail rosak: guna tetapan asal.
    }
  }

  Future<void> simpan({bool awan = false}) async {
    notifyListeners();
    final u = FirebaseAuth.instance.currentUser;
    if (awan && selaras && u != null) {
      // Tidak ditunggu: Firestore menghantar sendiri bila ada internet.
      unawaited(_dokumen(u.uid).set({
        'nama': nama,
        'jawatan': jawatan,
        'info': info,
        'download': download,
      }).catchError((_) {}));
    }
    final f = await _fail();
    await f.writeAsString(jsonEncode({
      'gelap': gelap,
      'sudahMula': sudahMula,
      'saiz': saizTulisan,
      'nama': nama,
      'jawatan': jawatan,
      'info': info,
      'bahasa': bahasa,
      'pemilik': pemilikData,
      'download': download,
    }));
  }

  Future<void> rekod(String laluan, String versi) async {
    if (download[laluan] == versi) return;
    download[laluan] = versi;
    await simpan(awan: true);
  }

  Future<void> padam(String laluan) async {
    final dir = await getApplicationSupportDirectory();
    final f = File('${dir.path}/${download[laluan]}.pdf');
    if (await f.exists()) await f.delete();
    download.remove(laluan);
    await simpan(awan: true);
  }

  Future<void> padamSemua() async {
    for (final laluan in download.keys.toList()) {
      await padam(laluan);
    }
  }
}

final tetapan = Tetapan();

Future<bool> sahkan(BuildContext context, String soalan) async {
  final jawapan = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      content: Text(soalan),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text('Batal'.tr)),
        FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text('Ya'.tr)),
      ],
    ),
  );
  return jawapan ?? false;
}

class Profil extends StatelessWidget {
  const Profil({super.key});

  Future<void> _sunting(BuildContext context) async {
    var nama = tetapan.nama;
    var jawatan = tetapan.jawatan;
    final info = Map<String, String>.of(tetapan.info);
    Widget ruang(String kunci, String label,
            {TextInputType? jenis, int baris = 1, int? had}) =>
        TextFormField(
          initialValue: info[kunci],
          keyboardType: jenis,
          minLines: 1,
          maxLines: baris,
          maxLength: had,
          decoration: InputDecoration(labelText: label.tr),
          onChanged: (v) => info[kunci] = v.trim(),
        );
    final simpan = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Sunting profil'.tr),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              initialValue: nama,
              decoration: InputDecoration(labelText: 'Nama'.tr),
              onChanged: (v) => nama = v.trim(),
            ),
            TextFormField(
              initialValue: jawatan,
              decoration: InputDecoration(labelText: 'Jawatan'.tr),
              onChanged: (v) => jawatan = v.trim(),
            ),
            ruang('umur', 'Umur', jenis: TextInputType.number),
            ruang('bio', 'Bio', baris: 3, had: 150),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text('Batal'.tr)),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text('Simpan'.tr)),
        ],
      ),
    );
    if (simpan == true) {
      tetapan.nama = nama;
      tetapan.jawatan = jawatan;
      info.removeWhere(
          (k, v) => v.isEmpty || (k != 'umur' && k != 'bio' && k != 'gambar'));
      tetapan.info = info;
      await tetapan.simpan(awan: true);
    }
  }

  Future<void> _pilihGambar(BuildContext context) async {
    final mesej = ScaffoldMessenger.of(context);
    try {
      // Dikecilkan supaya ringan dan muat disimpan dalam akaun.
      final fail = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 256,
          maxHeight: 256,
          imageQuality: 70);
      if (fail == null) return;
      final bait = await fail.readAsBytes();
      if (bait.length > 500000) {
        mesej.showSnackBar(SnackBar(
            content: Text('Gambar terlalu besar. Pilih gambar lain.'.tr)));
        return;
      }
      tetapan.info = {...tetapan.info, 'gambar': base64Encode(bait)};
      await tetapan.simpan(awan: true);
    } catch (_) {
      mesej.showSnackBar(
          SnackBar(content: Text('Gagal. Sila cuba lagi.'.tr)));
    }
  }

  Future<void> _tukarGambar(BuildContext context) async {
    if (tetapan.gambar == null) return _pilihGambar(context);
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: Text('Pilih dari galeri'.tr),
            onTap: () => Navigator.pop(c, 'pilih'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text('Buang gambar'.tr),
            onTap: () => Navigator.pop(c, 'buang'),
          ),
        ]),
      ),
    );
    if (!context.mounted) return;
    if (pilihan == 'pilih') await _pilihGambar(context);
    if (pilihan == 'buang') {
      tetapan.info = {...tetapan.info}..remove('gambar');
      await tetapan.simpan(awan: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tetapan,
      builder: (context, _) {
        final gambar = tetapan.gambar;
        final senarai = tetapan.download.keys.toList().reversed.toList();
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (tetapan.emel.isEmpty)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.login),
                  title: Text('Log masuk atau daftar'.tr),
                  subtitle: Text('Simpan senarai download dalam akaun anda'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => buka(context, const HalamanLogMasuk()),
                ),
              )
            else
              Card(
                child: ListTile(
                  leading: const Icon(Icons.verified_user),
                  title: Text(tetapan.emel),
                  trailing: TextButton(
                    onPressed: () async {
                      if (await sahkan(context, 'Log keluar?'.tr)) {
                        await logKeluar();
                      }
                    },
                    child: Text('Log keluar'.tr),
                  ),
                ),
              ),
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: GestureDetector(
                  onTap: () => _tukarGambar(context),
                  child: Stack(clipBehavior: Clip.none, children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: hijau,
                      foregroundColor: emas,
                      backgroundImage:
                          gambar == null ? null : MemoryImage(gambar),
                      child: gambar == null
                          ? const Icon(Icons.person, size: 32)
                          : null,
                    ),
                    const Positioned(
                      right: -4,
                      bottom: -4,
                      child: CircleAvatar(
                        radius: 11,
                        backgroundColor: emas,
                        child: Icon(Icons.photo_camera,
                            size: 13, color: Colors.white),
                      ),
                    ),
                  ]),
                ),
                title: Text(
                    tetapan.nama.isEmpty ? 'Nama anda'.tr : tetapan.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    tetapan.jawatan.isEmpty ? 'Jawatan'.tr : tetapan.jawatan),
                trailing: const Icon(Icons.edit),
                onTap: () => _sunting(context),
              ),
            ),
            if (tetapan.info['bio'] != null || tetapan.info['umur'] != null)
              Card(
                child: Column(children: [
                  for (final (kunci, label, ikon) in const [
                    ('bio', 'Bio', Icons.notes),
                    ('umur', 'Umur', Icons.cake_outlined),
                  ])
                    if (tetapan.info[kunci] != null)
                      ListTile(
                        leading: Icon(ikon),
                        title: Text(tetapan.info[kunci]!),
                        subtitle: Text(label.tr),
                      ),
                ]),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
              child: Text('Download PDF (${senarai.length})',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            if (senarai.isEmpty)
              Padding(
                padding: EdgeInsets.all(24),
                child: Text('PDF yang anda buka akan muncul di sini.'.tr,
                    textAlign: TextAlign.center),
              ),
            for (final p in senarai)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                  title: Text(tajukPdf(p)),
                  subtitle: Text(namaNegeri(p).tr),
                  trailing: IconButton(
                    tooltip: 'Padam'.tr,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      if (await sahkan(context, 'Padam PDF ini dari telefon?'.tr)) {
                        await tetapan.padam(p);
                      }
                    },
                  ),
                  onTap: () => buka(context, HalamanPdf(p)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class HalamanTetapan extends StatelessWidget {
  const HalamanTetapan({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tetapan,
      builder: (context, _) => Scaffold(
      appBar: AppBar(title: Text('Tetapan'.tr)),
      body: ListView(children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text('Bahasa'.tr),
            trailing: DropdownButton<String>(
              value: tetapan.bahasa,
              items: const [
                DropdownMenuItem(value: 'ms', child: Text('Bahasa Melayu')),
                DropdownMenuItem(value: 'en', child: Text('English')),
              ],
              onChanged: (v) {
                tetapan.bahasa = v!;
                tetapan.simpan();
              },
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: Text('Mod gelap'.tr),
            value: tetapan.gelap,
            onChanged: (v) {
              tetapan.gelap = v;
              tetapan.simpan();
            },
          ),
          ListTile(
            leading: Icon(Icons.format_size),
            title: Text('Saiz tulisan'.tr),
          ),
          Slider(
            min: 0.85,
            max: 1.3,
            divisions: 3,
            value: tetapan.saizTulisan.clamp(0.85, 1.3),
            label: '${(tetapan.saizTulisan * 100).round()}%',
            onChanged: (v) {
              tetapan.saizTulisan = v;
              tetapan.simpan();
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_sweep),
            title: Text('Padam semua PDF yang didownload'.tr),
            subtitle: Text('${tetapan.download.length} ${'fail'.tr}'),
            onTap: () async {
              if (await sahkan(context, 'Padam semua PDF dari telefon?'.tr)) {
                await tetapan.padamSemua();
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text('Tentang aplikasi'.tr),
            onTap: () => showDialog<void>(
              context: context,
              builder: (c) => AlertDialog(
                title: Text('Tentang aplikasi'.tr),
                content: Text('${'Versi'.tr} 1.0'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: Text('Tutup'.tr)),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
