import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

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

  // Gambar latar profil (teks base64 dalam info['latar']).
  String? _teksLatar;
  Uint8List? _baitLatar;
  Uint8List? get latar {
    final teks = info['latar'];
    if (teks != _teksLatar) {
      _teksLatar = teks;
      try {
        _baitLatar = teks == null ? null : base64Decode(teks);
      } on FormatException {
        _baitLatar = null;
      }
    }
    return _baitLatar;
  }

  // Video latar disimpan dalam telefon sahaja (terlalu besar untuk akaun).
  File? get video {
    final laluan = info['video'];
    if (laluan == null) return null;
    final fail = File(laluan);
    return fail.existsSync() ? fail : null;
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
          (k, v) => v.isEmpty || !const ['umur', 'bio', 'gambar', 'latar', 'video', 'potong']
          .contains(k));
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

  // Gambar atau video latar: hanya satu pada satu masa.
  Future<void> _gantiLatar(String? kunci, String? nilai,
      [String? potong]) async {
    final lama = tetapan.video;
    final info = {...tetapan.info}
      ..remove('latar')
      ..remove('video')
      ..remove('potong');
    if (kunci != null && nilai != null) info[kunci] = nilai;
    if (potong != null) info['potong'] = potong;
    tetapan.info = info;
    await tetapan.simpan(awan: true);
    if (lama != null && lama.path != nilai && await lama.exists()) {
      await lama.delete();
    }
  }

  Future<void> _tukarLatar(BuildContext context) async {
    final mesej = ScaffoldMessenger.of(context);
    void papar(String teks) =>
        mesej.showSnackBar(SnackBar(content: Text(teks.tr)));
    final ada = tetapan.latar != null || tetapan.video != null;
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.image),
            title: Text('Gambar latar'.tr),
            onTap: () => Navigator.pop(c, 'gambar'),
          ),
          ListTile(
            leading: const Icon(Icons.videocam),
            title: Text('Video latar'.tr),
            onTap: () => Navigator.pop(c, 'video'),
          ),
          if (ada)
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text('Buang latar'.tr),
              onTap: () => Navigator.pop(c, 'buang'),
            ),
        ]),
      ),
    );
    try {
      if (pilihan == 'gambar') {
        final fail = await ImagePicker().pickImage(
            source: ImageSource.gallery,
            maxWidth: 900,
            maxHeight: 900,
            imageQuality: 60);
        if (fail == null) return;
        final bait = await fail.readAsBytes();
        if (bait.length > 500000) {
          papar('Gambar terlalu besar. Pilih gambar lain.');
          return;
        }
        if (!context.mounted) return;
        final potong = await _potong(
            context,
            (a) => Image.memory(bait,
                fit: BoxFit.cover, alignment: a, gaplessPlayback: true));
        if (potong == null) return;
        await _gantiLatar('latar', base64Encode(bait), potong);
      } else if (pilihan == 'video') {
        final fail =
            await ImagePicker().pickVideo(source: ImageSource.gallery);
        if (fail == null) return;
        if (await fail.length() > 50 * 1024 * 1024) {
          papar('Video terlalu besar. Pilih video pendek.');
          return;
        }
        final dir = await getApplicationSupportDirectory();
        final laluan =
            '${dir.path}/latar_${DateTime.now().millisecondsSinceEpoch}.mp4';
        final salinan = await File(fail.path).copy(laluan);
        if (!context.mounted) return;
        final potong = await _potong(
            context, (a) => _VideoLatar(salinan, sejajar: a));
        if (potong == null) {
          await salinan.delete();
          return;
        }
        await _gantiLatar('video', laluan, potong);
      } else if (pilihan == 'buang') {
        await _gantiLatar(null, null);
      }
    } catch (_) {
      papar('Gagal. Sila cuba lagi.');
    }
  }

  Future<String?> _potong(
          BuildContext context, Widget Function(Alignment) isi) =>
      Navigator.push<String>(
          context, MaterialPageRoute(builder: (_) => _HalamanPotong(isi)));

  Widget _bulat(IconData ikon, String tip, VoidCallback tekan) => IconButton(
        tooltip: tip.tr,
        style: IconButton.styleFrom(
            backgroundColor: const Color(0x66000000),
            foregroundColor: Colors.white),
        icon: Icon(ikon),
        onPressed: tekan,
      );

  Widget _kepala(BuildContext context) {
    final gambar = tetapan.gambar;
    final video = tetapan.video;
    final latar = tetapan.latar;
    final warna = Theme.of(context).scaffoldBackgroundColor;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: SizedBox(
      height: 250,
      child: Stack(fit: StackFit.expand, children: [
        if (video != null)
          _dipotong(
              tetapan.info['potong'],
              (a) => _VideoLatar(video, key: ValueKey(video.path), sejajar: a))
        else if (latar != null)
          _dipotong(
              tetapan.info['potong'],
              (a) => Image.memory(latar,
                  fit: BoxFit.cover, alignment: a, gaplessPlayback: true))
        else
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [hijau, hijauGelap],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(Icons.mosque, size: 90, color: Color(0x33D4AF37)),
          ),
        // Pudar ke warna halaman di bahagian bawah.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [warna.withAlpha(0), warna],
              stops: const [0.55, 1],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned(
          right: 22,
          bottom: 22,
          child: GestureDetector(
                      onTap: () => _tukarGambar(context),
                      child: Stack(clipBehavior: Clip.none, children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: hijau,
                          foregroundColor: emas,
                          backgroundImage:
                              gambar == null ? null : MemoryImage(gambar),
                          child: gambar == null
                              ? const Icon(Icons.person, size: 52)
                              : null,
                        ),
                        const Positioned(
                          right: -2,
                          bottom: -2,
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: emas,
                            child: Icon(Icons.add,
                                size: 20, color: Colors.white),
                          ),
                        ),
                      ]),
                    ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Align(
              alignment: Alignment.topCenter,
              child: Row(children: [
                _bulat(Icons.edit, 'Tukar latar', () => _tukarLatar(context)),
                const Spacer(),
                _bulat(Icons.settings, 'Tetapan',
                    () => buka(context, const HalamanTetapan())),
              ]),
            ),
          ),
        ),
      ]),
      ),
    );
  }

  Widget _pil(IconData ikon, String teks, VoidCallback tekan) =>
      OutlinedButton.icon(
        onPressed: tekan,
        icon: Icon(ikon, size: 18),
        label: Text(teks),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tetapan,
      builder: (context, _) {
        final kelabu = Theme.of(context).colorScheme.onSurfaceVariant;
        final bio = tetapan.info['bio'];
        final umur = tetapan.info['umur'];
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            _kepala(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              tetapan.nama.isEmpty
                                  ? 'Nama anda'.tr
                                  : tetapan.nama,
                              style: const TextStyle(
                                  fontSize: 28, fontWeight: FontWeight.bold)),
                          Text(
                              tetapan.emel.isEmpty
                                  ? 'Belum log masuk'.tr
                                  : tetapan.emel,
                              style: TextStyle(color: kelabu)),
                          const SizedBox(height: 12),
                          Text(
                              tetapan.jawatan.isEmpty
                                  ? 'Jawatan'.tr
                                  : tetapan.jawatan,
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w600)),
                          if (umur != null)
                            Text('${'Umur'.tr}: $umur',
                                style: TextStyle(color: kelabu)),
                        ],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  ActionChip(
                    avatar: Icon(bio == null ? Icons.add : Icons.notes),
                    label: Text(bio ?? 'Tambah bio'.tr, maxLines: 3),
                    onPressed: () => _sunting(context),
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 10, runSpacing: 4, children: [
                    _pil(
                        Icons.picture_as_pdf,
                        'Download PDF (${tetapan.download.length})',
                        () => buka(context, const HalamanDownload())),
                    _pil(Icons.edit_note, 'Sunting profil'.tr,
                        () => _sunting(context)),
                    if (tetapan.emel.isEmpty)
                      _pil(Icons.login, 'Log masuk atau daftar'.tr,
                          () => buka(context, const HalamanLogMasuk()))
                    else
                      _pil(Icons.logout, 'Log keluar'.tr, () async {
                        if (await sahkan(context, 'Log keluar?'.tr)) {
                          await logKeluar();
                        }
                      }),
                  ]),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// Video latar: berulang tanpa bunyi.
class _VideoLatar extends StatefulWidget {
  const _VideoLatar(this.fail, {super.key, this.sejajar = Alignment.center});
  final File fail;
  final Alignment sejajar;

  @override
  State<_VideoLatar> createState() => _VideoLatarState();
}

class _VideoLatarState extends State<_VideoLatar> {
  late final VideoPlayerController pemain = VideoPlayerController.file(
      widget.fail,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));

  @override
  void initState() {
    super.initState();
    _mula();
  }

  Future<void> _mula() async {
    try {
      await pemain.initialize();
      await pemain.setVolume(0);
      await pemain.setLooping(true);
      await pemain.play();
      if (mounted) setState(() {});
    } catch (_) {
      // Format tidak disokong: kekal latar hijau.
    }
  }

  @override
  void dispose() {
    pemain.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!pemain.value.isInitialized) return const ColoredBox(color: hijauGelap);
    return FittedBox(
      fit: BoxFit.cover,
      alignment: widget.sejajar,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: pemain.value.size.width,
        height: pemain.value.size.height,
        child: VideoPlayer(pemain),
      ),
    );
  }
}

// Potongan disimpan sebagai "zum,x,y"; fail asal tidak diubah.
Widget _dipotong(String? potong, Widget Function(Alignment) isi) {
  final n = (potong ?? '').split(',').map(double.tryParse).toList();
  final ada = n.length == 3 && !n.contains(null);
  final zum = ada ? n[0]! : 1.0;
  final a = ada ? Alignment(n[1]!, n[2]!) : Alignment.center;
  return ClipRect(
      child: Transform.scale(scale: zum, alignment: a, child: isi(a)));
}

// Seret dan cubit untuk pilih bahagian latar, kemudian sahkan.
class _HalamanPotong extends StatefulWidget {
  const _HalamanPotong(this.isi);
  final Widget Function(Alignment) isi;

  @override
  State<_HalamanPotong> createState() => _HalamanPotongState();
}

class _HalamanPotongState extends State<_HalamanPotong> {
  double zum = 1, x = 0, y = 0;
  double zumMula = 1;

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('Potong latar'.tr),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onScaleStart: (_) => zumMula = zum,
        onScaleUpdate: (d) => setState(() {
          zum = (zumMula * d.scale).clamp(1.0, 4.0).toDouble();
          // Seret ke kanan menunjukkan bahagian kiri, dan sebaliknya.
          x = (x - d.focalPointDelta.dx * 2 / (lebar * (zum - 0.6)))
              .clamp(-1.0, 1.0)
              .toDouble();
          y = (y - d.focalPointDelta.dy * 2 / (250 * zum))
              .clamp(-1.0, 1.0)
              .toDouble();
        }),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            height: 250,
            width: lebar,
            foregroundDecoration:
                BoxDecoration(border: Border.all(color: emas, width: 2)),
            child: _dipotong('$zum,$x,$y', widget.isi),
          ),
          const SizedBox(height: 16),
          Text('Seret untuk gerakkan, cubit untuk besarkan.'.tr,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70)),
          Slider(
            value: zum,
            min: 1,
            max: 4,
            activeColor: emas,
            onChanged: (v) => setState(() => zum = v),
          ),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: OutlinedButton(
                style:
                    OutlinedButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(context),
                child: Text('Batal'.tr),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: hijau, foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(context, '$zum,$x,$y'),
                child: Text('Simpan'.tr),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class HalamanDownload extends StatelessWidget {
  const HalamanDownload({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tetapan,
      builder: (context, _) {
        final senarai = tetapan.download.keys.toList().reversed.toList();
        return Scaffold(
          appBar: AppBar(title: Text('Download PDF (${senarai.length})')),
          body: senarai.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('PDF yang anda buka akan muncul di sini.'.tr,
                        textAlign: TextAlign.center),
                  ),
                )
              : ListView(padding: const EdgeInsets.all(12), children: [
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
                ]),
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
                content: Text('${'Versi'.tr} 1.1'),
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
