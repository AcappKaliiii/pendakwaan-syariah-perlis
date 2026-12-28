import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import 'data.dart';

const hijau = Color(0xFF0B5D3B);
const hijauGelap = Color(0xFF06331F);
const emas = Color(0xFFD4AF37);

void main() => runApp(const AplikasiPendakwaan());

class AplikasiPendakwaan extends StatefulWidget {
  const AplikasiPendakwaan({super.key});

  @override
  State<AplikasiPendakwaan> createState() => _AplikasiPendakwaanState();
}

class _AplikasiPendakwaanState extends State<AplikasiPendakwaan> {
  ThemeMode mod = ThemeMode.light;

  ThemeData _tema(Brightness b) =>
      ThemeData(colorSchemeSeed: hijau, brightness: b);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pendakwaan Syariah Perlis',
      debugShowCheckedModeBanner: false,
      theme: _tema(Brightness.light),
      darkTheme: _tema(Brightness.dark),
      themeMode: mod,
      home: Rangka(
        tukarMod: () => setState(() => mod =
            mod == ThemeMode.light ? ThemeMode.dark : ThemeMode.light),
      ),
    );
  }
}

const pemilik = 'AcappKaliiii';
const repo = 'pendakwaan-syariah-perlis';

// Kod versi setiap PDF, supaya fail yang dikemas kini didownload semula.
final versiPdf = <String, String>{};

// Senarai PDF dibaca dari GitHub dan disimpan untuk kegunaan tanpa internet.
Future<List<String>> muatSemuaPdf() async {
  final dir = await getApplicationSupportDirectory();
  final simpanan = File('${dir.path}/senarai.json');
  String isi;
  try {
    final r = await http
        .get(Uri.https('api.github.com',
            '/repos/$pemilik/$repo/git/trees/main', {'recursive': '1'}))
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw HttpException('Ralat ${r.statusCode}');
    isi = r.body;
    await simpanan.writeAsString(isi);
  } catch (_) {
    if (!await simpanan.exists()) rethrow;
    isi = await simpanan.readAsString();
  }
  final senarai = <String>[];
  for (final f in jsonDecode(isi)['tree'] as List) {
    final p = f['path'] as String;
    if (p.startsWith('assets/pdf/') && p.toLowerCase().endsWith('.pdf')) {
      senarai.add(p);
      versiPdf[p] = f['sha'] as String;
    }
  }
  return senarai..sort();
}

// Download sekali sahaja; selepas itu dibuka dari telefon.
Future<File> ambilPdf(String laluan) async {
  final dir = await getApplicationSupportDirectory();
  final fail = File('${dir.path}/${versiPdf[laluan]}.pdf');
  if (await fail.exists()) return fail;
  final url = Uri(
    scheme: 'https',
    host: 'raw.githubusercontent.com',
    pathSegments: [pemilik, repo, 'main', ...laluan.split('/')],
  );
  final klien = http.Client();
  try {
    final r = await klien.send(http.Request('GET', url));
    if (r.statusCode != 200) throw HttpException('Ralat ${r.statusCode}');
    final sementara = File('${fail.path}.tmp');
    await r.stream.pipe(sementara.openWrite());
    return sementara.rename(fail.path);
  } finally {
    klien.close();
  }
}

String tajukPdf(String laluan) => laluan
    .split('/')
    .last
    .replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '')
    .replaceAll('_', ' ');

String namaNegeri(String laluan) {
  for (final n in senaraiNegeri) {
    if (laluan.startsWith('assets/pdf/${n.folder}/')) return n.nama;
  }
  return '';
}

// Halaman baru muncul secara pudar dan meluncur dari bawah.
void buka(BuildContext context, Widget halaman) {
  Navigator.push(
    context,
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (_, __, ___) => halaman,
      transitionsBuilder: (_, animasi, __, anak) {
        final lengkung =
            CurvedAnimation(parent: animasi, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: lengkung,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
                .animate(lengkung),
            child: anak,
          ),
        );
      },
    ),
  );
}

// Kad mengecil sedikit semasa ditekan.
class Tekan extends StatefulWidget {
  const Tekan({super.key, required this.child});
  final Widget child;

  @override
  State<Tekan> createState() => _TekanState();
}

class _TekanState extends State<Tekan> {
  bool ditekan = false;

  void _set(bool v) => setState(() => ditekan = v);

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: ditekan ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class Rangka extends StatefulWidget {
  const Rangka({super.key, required this.tukarMod});
  final VoidCallback tukarMod;

  @override
  State<Rangka> createState() => _RangkaState();
}

class _RangkaState extends State<Rangka> {
  int tab = 0;
  List<String> pdf = [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final senarai = await muatSemuaPdf();
      if (mounted) setState(() => pdf = senarai);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Senarai PDF gagal dimuat. Semak internet.'),
        duration: const Duration(days: 1),
        action: SnackBarAction(label: 'Cuba lagi', onPressed: _muat),
      ));
    }
  }

  void pergi(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    const tajuk = ['Utama', 'Enakmen Negeri', 'Jenis Kes', 'Carian Dokumen'];
    final halaman = [
      Utama(pdf: pdf, pergi: pergi),
      GridNegeri(pdf: pdf),
      const SenaraiKes(),
      Carian(pdf: pdf),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: hijauGelap,
        foregroundColor: Colors.white,
        title: Text(tajuk[tab]),
        actions: [
          IconButton(
            tooltip: 'Tukar mod cerah/gelap',
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.tukarMod,
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(key: ValueKey(tab), child: halaman[tab]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: pergi,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Utama'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Enakmen'),
          NavigationDestination(icon: Icon(Icons.gavel), label: 'Jenis Kes'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Carian'),
        ],
      ),
    );
  }
}

class Utama extends StatelessWidget {
  const Utama({super.key, required this.pdf, required this.pergi});
  final List<String> pdf;
  final void Function(int) pergi;

  Widget _angka(String nilai, String label) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(children: [
              Text(nilai,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold)),
              Text(label),
            ]),
          ),
        ),
      );

  Widget _menu(IconData ikon, String tajuk, String huraian, VoidCallback tekan) =>
      Tekan(
        child: Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: hijau,
            foregroundColor: emas,
            child: Icon(ikon),
          ),
          title: Text(tajuk,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(huraian),
          trailing: const Icon(Icons.chevron_right),
          onTap: tekan,
        ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [hijau, hijauGelap],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: emas, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Image.asset('assets/logo/logo_perlis.png',
                    width: 80, height: 80),
              ),
              SizedBox(height: 12),
              Text('Pendakwaan Syariah',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              Text('Negeri Perlis',
                  style: TextStyle(color: emas, fontSize: 18)),
              SizedBox(height: 8),
              Text('Rujukan enakmen dan jenis kes jenayah syariah',
                  style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          _angka('${senaraiNegeri.length}', 'Negeri'),
          _angka('${senaraiJenisKes.length}', 'Kategori'),
          _angka('${pdf.length}', 'Dokumen'),
        ]),
        const SizedBox(height: 12),
        _menu(Icons.star, 'Enakmen Perlis', 'Akses pantas dokumen negeri Perlis',
            () {
          final perlis = senaraiNegeri.firstWhere((n) => n.folder == 'perlis');
          buka(context, HalamanEnakmen(negeri: perlis, pdf: pdf));
        }),
        _menu(Icons.menu_book, 'Enakmen Semua Negeri',
            'Pilih enakmen mengikut negeri', () => pergi(1)),
        _menu(Icons.gavel, 'Jenis Kes', 'Kategori dan contoh kesalahan',
            () => pergi(2)),
        _menu(Icons.search, 'Carian Dokumen', 'Cari PDF merentas negeri',
            () => pergi(3)),
      ],
    );
  }
}

class GridNegeri extends StatelessWidget {
  const GridNegeri({super.key, required this.pdf});
  final List<String> pdf;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisExtent: 150,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: senaraiNegeri.length,
      itemBuilder: (context, i) {
        final n = senaraiNegeri[i];
        final jumlah =
            pdf.where((p) => p.startsWith('assets/pdf/${n.folder}/')).length;
        return Tekan(
            child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => buka(context, HalamanEnakmen(negeri: n, pdf: pdf)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    backgroundColor: hijau,
                    foregroundColor: emas,
                    child: Icon(Icons.account_balance),
                  ),
                  const SizedBox(height: 8),
                  Text(n.nama,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('$jumlah dokumen'),
                ],
              ),
            ),
          ),
        ));
      },
    );
  }
}

class KadPdf extends StatelessWidget {
  const KadPdf(this.laluan, {super.key});
  final String laluan;

  @override
  Widget build(BuildContext context) {
    return Tekan(
        child: Card(
      child: ListTile(
        leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
        title: Text(tajukPdf(laluan)),
        subtitle: Text(namaNegeri(laluan)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => buka(context, HalamanPdf(laluan)),
      ),
    ));
  }
}

class HalamanEnakmen extends StatelessWidget {
  const HalamanEnakmen({super.key, required this.negeri, required this.pdf});
  final Negeri negeri;
  final List<String> pdf;

  @override
  Widget build(BuildContext context) {
    final fail = pdf
        .where((p) => p.startsWith('assets/pdf/${negeri.folder}/'))
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text('Enakmen ${negeri.nama}')),
      body: fail.isEmpty
          ? const Center(child: Text('Belum ada PDF untuk negeri ini.'))
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [for (final f in fail) KadPdf(f)],
            ),
    );
  }
}

class SenaraiKes extends StatelessWidget {
  const SenaraiKes({super.key});

  static const ikon = [
    Icons.shield,
    Icons.mosque,
    Icons.people,
    Icons.family_restroom,
    Icons.no_drinks,
    Icons.casino,
    Icons.nightlight_round,
    Icons.more_horiz,
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (var i = 0; i < senaraiJenisKes.length; i++)
          Card(
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: hijau,
                foregroundColor: emas,
                child: Icon(ikon[i % ikon.length]),
              ),
              title: Text(senaraiJenisKes[i].nama),
              subtitle: Text('${senaraiJenisKes[i].contoh.length} contoh'),
              children: [
                for (final c in senaraiJenisKes[i].contoh)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text(c),
                  ),
              ],
            ),
          ),
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text('Rujukan umum sahaja. Kesalahan dan hukuman berbeza '
              'mengikut negeri; rujuk enakmen terkini.'),
        ),
      ],
    );
  }
}

class Carian extends StatefulWidget {
  const Carian({super.key, required this.pdf});
  final List<String> pdf;

  @override
  State<Carian> createState() => _CarianState();
}

class _CarianState extends State<Carian> {
  String kata = '';

  @override
  Widget build(BuildContext context) {
    final hasil = widget.pdf
        .where((p) => '${tajukPdf(p)} ${namaNegeri(p)}'
            .toLowerCase()
            .contains(kata.toLowerCase()))
        .toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: 'Tajuk dokumen atau negeri',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
          ),
          onChanged: (v) => setState(() => kata = v),
        ),
      ),
      Expanded(
        child: hasil.isEmpty
            ? const Center(child: Text('Tiada dokumen dijumpai.'))
            : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [for (final p in hasil) KadPdf(p)],
              ),
      ),
    ]);
  }
}


class HalamanPdf extends StatefulWidget {
  const HalamanPdf(this.laluan, {super.key});
  final String laluan;

  @override
  State<HalamanPdf> createState() => _HalamanPdfState();
}

class _HalamanPdfState extends State<HalamanPdf> {
  late Future<File> fail = ambilPdf(widget.laluan);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tajukPdf(widget.laluan))),
      body: FutureBuilder<File>(
        future: fail,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Sedang download PDF...'),
              ]),
            );
          }
          if (snap.hasError) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('Gagal download. Semak internet.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => setState(() {
                    fail = ambilPdf(widget.laluan);
                  }),
                  child: const Text('Cuba lagi'),
                ),
              ]),
            );
          }
          return PdfViewer.file(snap.data!.path);
        },
      ),
    );
  }
}
