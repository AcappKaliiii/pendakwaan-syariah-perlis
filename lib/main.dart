import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';

import 'data.dart';

void main() => runApp(const AplikasiPendakwaan());

class AplikasiPendakwaan extends StatelessWidget {
  const AplikasiPendakwaan({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pendakwaan Syariah Perlis',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0B5D3B)),
      home: const HalamanUtama(),
    );
  }
}

class HalamanUtama extends StatelessWidget {
  const HalamanUtama({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pendakwaan Syariah Perlis'),
          bottom: const TabBar(tabs: [
            Tab(icon: Icon(Icons.menu_book), text: 'Enakmen'),
            Tab(icon: Icon(Icons.gavel), text: 'Jenis Kes'),
          ]),
        ),
        body: const TabBarView(children: [SenaraiNegeri(), SenaraiKes()]),
      ),
    );
  }
}

class SenaraiNegeri extends StatefulWidget {
  const SenaraiNegeri({super.key});

  @override
  State<SenaraiNegeri> createState() => _SenaraiNegeriState();
}

class _SenaraiNegeriState extends State<SenaraiNegeri> {
  String carian = '';

  @override
  Widget build(BuildContext context) {
    final hasil = senaraiNegeri
        .where((n) => n.nama.toLowerCase().contains(carian.toLowerCase()))
        .toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Cari negeri',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => carian = v),
        ),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: hasil.length,
          itemBuilder: (context, i) => ListTile(
            leading: const Icon(Icons.location_on),
            title: Text(hasil[i].nama),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => HalamanEnakmen(hasil[i])),
            ),
          ),
        ),
      ),
    ]);
  }
}

class HalamanEnakmen extends StatefulWidget {
  const HalamanEnakmen(this.negeri, {super.key});
  final Negeri negeri;

  @override
  State<HalamanEnakmen> createState() => _HalamanEnakmenState();
}

class _HalamanEnakmenState extends State<HalamanEnakmen> {
  late final Future<List<String>> senaraiPdf = _muatPdf();

  // Semua PDF dalam folder negeri disenaraikan secara automatik.
  Future<List<String>> _muatPdf() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final awalan = 'assets/pdf/${widget.negeri.folder}/';
    return manifest
        .listAssets()
        .where((a) => a.startsWith(awalan) && a.toLowerCase().endsWith('.pdf'))
        .toList()
      ..sort();
  }

  String _tajuk(String laluan) => laluan
      .split('/')
      .last
      .replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '')
      .replaceAll('_', ' ');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Enakmen ${widget.negeri.nama}')),
      body: FutureBuilder<List<String>>(
        future: senaraiPdf,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Ralat: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final fail = snap.data!;
          if (fail.isEmpty) {
            return const Center(child: Text('Belum ada PDF untuk negeri ini.'));
          }
          return ListView(children: [
            for (final f in fail)
              ListTile(
                leading: const Icon(Icons.picture_as_pdf),
                title: Text(_tajuk(f)),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: Text(_tajuk(f))),
                      body: PdfViewer.asset(f),
                    ),
                  ),
                ),
              ),
          ]);
        },
      ),
    );
  }
}

class SenaraiKes extends StatelessWidget {
  const SenaraiKes({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      for (final k in senaraiJenisKes)
        ExpansionTile(
          title: Text(k.nama),
          children: [
            for (final c in k.contoh)
              ListTile(dense: true, leading: const Icon(Icons.circle, size: 8), title: Text(c)),
          ],
        ),
      const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Senarai ini rujukan umum sahaja. Kesalahan dan hukuman '
            'berbeza mengikut negeri; rujuk enakmen terkini.'),
      ),
    ]);
  }
}
