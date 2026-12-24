class Negeri {
  const Negeri(this.folder, this.nama);
  final String folder;
  final String nama;
}

const senaraiNegeri = <Negeri>[
  Negeri('johor', 'Johor'),
  Negeri('kedah', 'Kedah'),
  Negeri('kelantan', 'Kelantan'),
  Negeri('melaka', 'Melaka'),
  Negeri('negeri_sembilan', 'Negeri Sembilan'),
  Negeri('pahang', 'Pahang'),
  Negeri('perak', 'Perak'),
  Negeri('perlis', 'Perlis'),
  Negeri('pulau_pinang', 'Pulau Pinang'),
  Negeri('sabah', 'Sabah'),
  Negeri('sarawak', 'Sarawak'),
  Negeri('selangor', 'Selangor'),
  Negeri('terengganu', 'Terengganu'),
  Negeri('wilayah_persekutuan', 'Wilayah Persekutuan'),
];

class JenisKes {
  const JenisKes(this.nama, this.contoh);
  final String nama;
  final List<String> contoh;
}

// Pengelompokan umum untuk rujukan. Sahkan dengan enakmen negeri berkenaan.
const senaraiJenisKes = <JenisKes>[
  JenisKes('Kesalahan berkaitan akidah', ['Pemujaan salah', 'Mengaku bukan Islam untuk mengelak tindakan']),
  JenisKes('Kesalahan terhadap kesucian agama Islam', ['Menghina agama Islam atau al-Quran', 'Mengajar agama tanpa tauliah', 'Ingkar fatwa']),
  JenisKes('Kesalahan kesusilaan', ['Khalwat', 'Persetubuhan luar nikah', 'Perbuatan tidak sopan di tempat awam']),
  JenisKes('Kesalahan matrimoni dan keluarga', ['Poligami tanpa kebenaran', 'Nikah tanpa kebenaran', 'Cerai di luar mahkamah']),
  JenisKes('Minuman memabukkan', ['Meminum minuman yang memabukkan']),
  JenisKes('Perjudian', ['Berjudi atau berada di premis judi']),
  JenisKes('Kesalahan bulan Ramadan', ['Makan atau minum di tempat awam pada siang hari', 'Menjual makanan untuk dimakan serta-merta']),
  JenisKes('Kesalahan lain', ['Tidak menunaikan solat Jumaat', 'Menghalang pegawai agama menjalankan tugas']),
];
