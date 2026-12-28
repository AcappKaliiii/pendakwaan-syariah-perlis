import 'profil.dart';

// Terjemahan: teks Bahasa Melayu -> English.
extension Terjemah on String {
  String get tr =>
      tetapan.bahasa == 'en' ? (_inggeris[this] ?? this) : this;
}

const _inggeris = <String, String>{
  'Utama': 'Home',
  'Enakmen': 'Enactments',
  'Enakmen Negeri': 'State Enactments',
  'Jenis Kes': 'Case Types',
  'Carian': 'Search',
  'Carian Dokumen': 'Document Search',
  'Profil': 'Profile',
  'Tetapan': 'Settings',
  'Bahasa': 'Language',
  'Senarai PDF gagal dimuat. Semak internet.':
      'Could not load the PDF list. Check your internet.',
  'Cuba lagi': 'Try again',
  'Pendakwaan Syariah': 'Syariah Prosecution',
  'Negeri Perlis': 'State of Perlis',
  'Rujukan enakmen dan jenis kes jenayah syariah':
      'Reference for enactments and syariah criminal case types',
  'Negeri': 'States',
  'Kategori': 'Categories',
  'Dokumen': 'Documents',
  'dokumen': 'documents',
  'Enakmen Perlis': 'Perlis Enactments',
  'Akses pantas dokumen negeri Perlis': 'Quick access to Perlis documents',
  'Enakmen Semua Negeri': 'All State Enactments',
  'Pilih enakmen mengikut negeri': 'Choose enactments by state',
  'Kategori dan contoh kesalahan': 'Categories and example offences',
  'Cari PDF merentas negeri': 'Search PDFs across states',
  'Belum ada PDF untuk negeri ini.': 'No PDFs for this state yet.',
  'contoh': 'examples',
  'Rujukan umum sahaja. Kesalahan dan hukuman berbeza mengikut negeri; rujuk enakmen terkini.':
      'General reference only. Offences and penalties differ by state; refer to the latest enactment.',
  'Tajuk dokumen atau negeri': 'Document title or state',
  'Tiada dokumen dijumpai.': 'No documents found.',
  'Sedang download PDF...': 'Downloading PDF...',
  'Gagal download. Semak internet.': 'Download failed. Check your internet.',
  'Batal': 'Cancel',
  'Ya': 'Yes',
  'Sunting profil': 'Edit profile',
  'Nama': 'Name',
  'Jawatan': 'Position',
  'Simpan': 'Save',
  'Nama anda': 'Your name',
  'PDF yang anda buka akan muncul di sini.': 'PDFs you open will appear here.',
  'Padam': 'Delete',
  'Padam PDF ini dari telefon?': 'Delete this PDF from your phone?',
  'Mod gelap': 'Dark mode',
  'Saiz tulisan': 'Text size',
  'Padam semua PDF yang didownload': 'Delete all downloaded PDFs',
  'fail': 'files',
  'Padam semua PDF dari telefon?': 'Delete all PDFs from your phone?',
  'Rujukan enakmen dan jenis kes jenayah syariah. Sila sahkan dengan warta terkini.':
      'Reference for enactments and syariah criminal case types. Please verify against the latest gazette.',
  'Tentang aplikasi': 'About this app',
  'Wilayah Persekutuan': 'Federal Territories',
  'Kesalahan berkaitan akidah': 'Offences relating to aqidah (faith)',
  'Pemujaan salah': 'Wrongful worship',
  'Mengaku bukan Islam untuk mengelak tindakan':
      'Claiming to be non-Muslim to avoid action',
  'Kesalahan terhadap kesucian agama Islam':
      'Offences against the sanctity of Islam',
  'Menghina agama Islam atau al-Quran': 'Insulting Islam or the Quran',
  'Mengajar agama tanpa tauliah': 'Teaching religion without accreditation',
  'Ingkar fatwa': 'Defying a fatwa',
  'Kesalahan kesusilaan': 'Moral offences',
  'Khalwat': 'Khalwat (close proximity)',
  'Persetubuhan luar nikah': 'Sexual intercourse outside marriage',
  'Perbuatan tidak sopan di tempat awam': 'Indecent acts in public',
  'Kesalahan matrimoni dan keluarga': 'Matrimonial and family offences',
  'Poligami tanpa kebenaran': 'Polygamy without permission',
  'Nikah tanpa kebenaran': 'Marriage without permission',
  'Cerai di luar mahkamah': 'Divorce outside court',
  'Minuman memabukkan': 'Intoxicating drinks',
  'Meminum minuman yang memabukkan': 'Consuming intoxicating drinks',
  'Perjudian': 'Gambling',
  'Berjudi atau berada di premis judi':
      'Gambling or being in a gambling premises',
  'Kesalahan bulan Ramadan': 'Ramadan offences',
  'Makan atau minum di tempat awam pada siang hari':
      'Eating or drinking in public during the day',
  'Menjual makanan untuk dimakan serta-merta':
      'Selling food for immediate consumption',
  'Kesalahan lain': 'Other offences',
  'Tidak menunaikan solat Jumaat': 'Not performing Friday prayers',
  'Menghalang pegawai agama menjalankan tugas':
      'Obstructing a religious officer',
};
