// Data statis Finly: jenis cupang, penyakit, barang toko, akuarium, permainan, panduan.

class Jenis {
  final String id, nama, sifat, rawat, keluarga, ds, ciri, asal, alasan;
  final bool jantan, solid, kiri, siripPanjang;
  final int harga;
  final String? mirip;
  const Jenis({
    required this.id,
    required this.nama,
    required this.sifat,
    required this.rawat,
    required this.keluarga,
    required this.ds,
    required this.ciri,
    required this.asal,
    required this.alasan,
    required this.harga,
    this.jantan = true,
    this.solid = false,
    this.kiri = false,
    this.siripPanjang = true,
    this.mirip,
  });
  String get img => 'assets/fish/$id.webp';
  String get kelamin => jantan ? 'jantan' : 'betina';
}

const _hmAlasan = 'Siripnya lebar dan berat sehingga mudah robek. Hindari arus kuat dan dekorasi tajam.';
const _pkAlasan = 'Sirip pendek jarang robek dan badannya kuat. Cocok untuk pemula.';
const _hmCiri = 'Ekor terbuka hampir 180° saat mengembang, membentuk huruf D.';
const _pkCiri = 'Badan kokoh dengan sirip pendek dan membulat.';
const _solidAsal = 'Warna rata hasil seleksi peternak selama beberapa generasi.';

const jenisList = <Jenis>[
  // Solid, satu warna
  Jenis(id: 'hmmagenta', nama: 'Halfmoon Magenta', sifat: 'Anggun', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 380, solid: true, kiri: true,
      ds: 'Magenta rata dari kepala sampai ujung sirip.', ciri: _hmCiri, asal: _solidAsal, alasan: _hmAlasan, mirip: 'hmbubblegum'),
  Jenis(id: 'hmgold', nama: 'Halfmoon Gold', sifat: 'Ramah', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 360, solid: true, kiri: true,
      ds: 'Kuning keemasan yang berkilau saat kena cahaya.', ciri: _hmCiri, asal: _solidAsal, alasan: _hmAlasan, mirip: 'hmyellow'),
  Jenis(id: 'pksuperred', nama: 'Plakat Super Red', sifat: 'Gagah', rawat: 'Mudah', keluarga: 'Plakat', harga: 300, solid: true, siripPanjang: false,
      ds: 'Merah pekat menyala di seluruh badan.', ciri: _pkCiri, asal: _solidAsal, alasan: _pkAlasan, mirip: 'pkreddragon'),
  Jenis(id: 'hmbubblegum', nama: 'Halfmoon Bubblegum', sifat: 'Manis', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 380, solid: true,
      ds: 'Merah muda lembut seperti permen karet.', ciri: _hmCiri, asal: _solidAsal, alasan: _hmAlasan, mirip: 'hmmagenta'),
  Jenis(id: 'hmpinkwhite', nama: 'Halfmoon Pastel', sifat: 'Lembut', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 360, solid: true, kiri: true,
      ds: 'Badan putih dengan sirip merah muda pucat.', ciri: _hmCiri, asal: _solidAsal, alasan: _hmAlasan, mirip: 'hmpink'),
  // Semua jenis
  Jenis(id: 'hmyellow', nama: 'Halfmoon Yellow Rim', sifat: 'Anggun', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 420, kiri: true,
      ds: 'Sirip kuning dengan tepi biru tua.', ciri: _hmCiri, asal: 'Warna tepi sirip hasil seleksi peternak.', alasan: _hmAlasan, mirip: 'hmgold'),
  Jenis(id: 'pkreddragon', nama: 'Plakat Red Dragon', sifat: 'Pemberani', rawat: 'Mudah', keluarga: 'Plakat', harga: 400, siripPanjang: false, kiri: true,
      ds: 'Sisik putih tebal seperti zirah, sirip merah.', ciri: 'Sisik tebal mengilap menutupi badan seperti zirah naga.', asal: 'Dikembangkan peternak Thailand dan Indonesia.', alasan: _pkAlasan, mirip: 'pksuperred'),
  Jenis(id: 'hmpanda', nama: 'Halfmoon Panda', sifat: 'Kalem', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 450, kiri: true,
      ds: 'Putih dengan bercak hitam seperti panda.', ciri: _hmCiri, asal: 'Corak hasil gen marmer yang bisa berubah seiring umur.', alasan: _hmAlasan, mirip: 'koi'),
  Jenis(id: 'pksamurai', nama: 'Plakat Black Samurai', sifat: 'Galak', rawat: 'Mudah', keluarga: 'Plakat', harga: 420, siripPanjang: false,
      ds: 'Hitam pekat dengan sisik keperakan.', ciri: 'Badan hitam dengan sisik metalik yang tampak seperti baju zirah.', asal: 'Populer di kalangan penghobi Thailand.', alasan: _pkAlasan, mirip: 'pkavatar'),
  Jenis(id: 'koi', nama: 'Halfmoon Koi', sifat: 'Kalem', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 450,
      ds: 'Belang merah, hitam, dan putih seperti ikan koi.', ciri: 'Belang tiga warna di badan dan sirip, mirip ikan koi Jepang.', asal: 'Dikembangkan dari gen marmer, populer di Indonesia sejak 2010-an.',
      alasan: 'Siripnya panjang dan coraknya bisa berubah. Butuh air bersih supaya warnanya tetap cerah.', mirip: 'pkgalaxy'),
  Jenis(id: 'cttricolor', nama: 'Crowntail Tricolor', sifat: 'Galak', rawat: 'Sedang', keluarga: 'Crowntail', harga: 320, kiri: true,
      ds: 'Tiga warna dengan ujung sirip runcing.', ciri: 'Jari-jari sirip memanjang melewati selaput sirip sehingga tampak berduri.', asal: 'Crowntail pertama dikembangkan di Jakarta akhir 1990-an.',
      alasan: 'Jari-jari siripnya mudah patah kalau air kotor. Ganti air rutin.', mirip: 'crowntail'),
  Jenis(id: 'hmblackorange', nama: 'Halfmoon Black Orange', sifat: 'Pemberani', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 420,
      ds: 'Hitam dengan cincin oranye di sirip.', ciri: _hmCiri, asal: 'Warna dua lapis hasil seleksi peternak.', alasan: _hmAlasan, mirip: 'hmcopper'),
  Jenis(id: 'pkmetallic', nama: 'Plakat Metallic', sifat: 'Lincah', rawat: 'Mudah', keluarga: 'Plakat', harga: 380, siripPanjang: false, kiri: true,
      ds: 'Warna-warni dengan kilau logam.', ciri: _pkCiri, asal: 'Kilau metalik berasal dari persilangan dengan cupang liar.', alasan: _pkAlasan, mirip: 'pkgalaxy'),
  Jenis(id: 'hmcandy', nama: 'Halfmoon Candy', sifat: 'Manis', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 400, kiri: true,
      ds: 'Merah muda dan kuning seperti permen.', ciri: _hmCiri, asal: 'Corak multiwarna hasil seleksi peternak.', alasan: _hmAlasan, mirip: 'hmbubblegum'),
  Jenis(id: 'hmcopper', nama: 'Halfmoon Copper', sifat: 'Tenang', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 400, kiri: true,
      ds: 'Oranye tembaga dengan badan bercorak gelap.', ciri: _hmCiri, asal: 'Kilau tembaga dari gen metalik.', alasan: _hmAlasan, mirip: 'hmblackorange'),
  Jenis(id: 'crowntail', nama: 'Crowntail', sifat: 'Galak', rawat: 'Sedang', keluarga: 'Crowntail', harga: 280, kiri: true,
      ds: 'Ujung sirip runcing seperti mahkota.', ciri: 'Jari-jari sirip memanjang melewati selaput sirip sehingga terlihat berduri.', asal: 'Pertama dikembangkan di Jakarta, Indonesia, akhir 1990-an.',
      alasan: 'Jari-jari siripnya mudah patah kalau air kotor. Ganti air rutin.', mirip: 'cttricolor'),
  Jenis(id: 'pkbluerim', nama: 'Plakat Blue Rim', sifat: 'Penasaran', rawat: 'Mudah', keluarga: 'Plakat', harga: 340, siripPanjang: false,
      ds: 'Badan pucat dengan tepi sirip biru tua.', ciri: _pkCiri, asal: 'Warna tepi hasil seleksi peternak.', alasan: _pkAlasan, mirip: 'pkplatinum'),
  Jenis(id: 'hmemerald', nama: 'Halfmoon Emerald', sifat: 'Tenang', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 480,
      ds: 'Sirip hijau zamrud berkilau.', ciri: _hmCiri, asal: 'Warna hijau termasuk langka pada cupang.', alasan: _hmAlasan, mirip: 'hmgold'),
  Jenis(id: 'pkgalaxy', nama: 'Plakat Koi Galaxy', sifat: 'Lincah', rawat: 'Mudah', keluarga: 'Plakat', harga: 420, siripPanjang: false, kiri: true,
      ds: 'Belang koi dengan bintik berkilau seperti galaksi.', ciri: _pkCiri, asal: 'Dikembangkan dari gen marmer di Indonesia dan Thailand.', alasan: _pkAlasan, mirip: 'koi'),
  Jenis(id: 'halfmoon', nama: 'Halfmoon', sifat: 'Anggun', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 300,
      ds: 'Ekor mengembang 180° seperti kipas.', ciri: _hmCiri, asal: 'Hasil seleksi peternak Amerika Serikat sejak 1980-an, lalu populer di Thailand dan Indonesia.', alasan: _hmAlasan, mirip: 'veiltail'),
  Jenis(id: 'deltanemo', nama: 'Delta Nemo', sifat: 'Ceria', rawat: 'Sedang', keluarga: 'Delta', harga: 280,
      ds: 'Merah-oranye dengan bercak hitam dan tepi pucat.', ciri: 'Ekor melebar seperti huruf delta, tapi tidak sampai 180°.', asal: 'Warna "nemo" diambil dari mirip ikan badut.', alasan: _hmAlasan, mirip: 'halfmoon'),
  Jenis(id: 'pkplatinum', nama: 'Plakat Platinum', sifat: 'Santai', rawat: 'Mudah', keluarga: 'Plakat', harga: 400, siripPanjang: false,
      ds: 'Putih mutiara mengilap di seluruh tubuh.', ciri: _pkCiri, asal: 'Warna platinum hasil seleksi warna putih metalik.', alasan: _pkAlasan, mirip: 'dumbo'),
  Jenis(id: 'hmpink', nama: 'Halfmoon Pink', sifat: 'Lembut', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 380, kiri: true,
      ds: 'Merah muda pucat dengan sirip lebar.', ciri: _hmCiri, asal: _solidAsal, alasan: _hmAlasan, mirip: 'hmpinkwhite'),
  Jenis(id: 'veiltail', nama: 'Veiltail', sifat: 'Manja', rawat: 'Mudah', keluarga: 'Veiltail', harga: 150,
      ds: 'Ekor panjang menjuntai ke bawah.', ciri: 'Ekor panjang dan jatuh ke bawah seperti kerudung.', asal: 'Jenis sirip panjang tertua yang dijual di toko ikan.', alasan: 'Paling umum dan cukup tahan banting.', mirip: 'halfmoon'),
  Jenis(id: 'pkyellow', nama: 'Plakat Yellow Fancy', sifat: 'Rakus', rawat: 'Mudah', keluarga: 'Plakat', harga: 360, siripPanjang: false,
      ds: 'Kuning cerah dengan corak hitam.', ciri: _pkCiri, asal: 'Corak fancy hasil gen marmer.', alasan: _pkAlasan, mirip: 'pkgalaxy'),
  Jenis(id: 'dumbo', nama: 'Dumbo Ear', sifat: 'Santai', rawat: 'Sedang', keluarga: 'Dumbo', harga: 400, kiri: true,
      ds: 'Sirip dada besar seperti telinga gajah.', ciri: 'Sirip dada sangat lebar dan bergerak seperti telinga gajah.', asal: 'Dikembangkan di Thailand, dikenal juga sebagai Elephant Ear.',
      alasan: 'Sirip dadanya besar sehingga berenangnya pelan. Jaga arus tetap tenang.', mirip: 'pkplatinum'),
  Jenis(id: 'hmlavender', nama: 'Halfmoon Lavender', sifat: 'Pendiam', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 420,
      ds: 'Lavender lembut dengan kilau merah muda.', ciri: _hmCiri, asal: _solidAsal, alasan: _hmAlasan, mirip: 'hmpink'),
  Jenis(id: 'pkavatar', nama: 'Plakat Avatar', sifat: 'Cuek', rawat: 'Mudah', keluarga: 'Plakat', harga: 400, siripPanjang: false,
      ds: 'Badan krem dengan sirip bergaris kebiruan.', ciri: _pkCiri, asal: 'Kilau metalik hasil persilangan.', alasan: _pkAlasan, mirip: 'pksamurai'),
  Jenis(id: 'grizzle', nama: 'Halfmoon Grizzle', sifat: 'Tenang', rawat: 'Sedang', keluarga: 'Halfmoon', harga: 350,
      ds: 'Sirip biru dengan bintik pucat menyebar.', ciri: 'Warna dasar terang dengan bintik gelap menyebar tidak beraturan.', asal: 'Pola hasil persilangan marmer dari peternak Thailand.',
      alasan: 'Perawatannya sama dengan Halfmoon. Polanya bisa sedikit berubah seiring umur.', mirip: 'halfmoon'),
  Jenis(id: 'doubletail', nama: 'Double Tail', sifat: 'Pemalu', rawat: 'Sedang', keluarga: 'Double Tail', harga: 320,
      ds: 'Ekor terbelah menjadi dua.', ciri: 'Dua lobus ekor dan sirip punggung yang lebar.', asal: 'Mutasi yang dikembangkan peternak Thailand.',
      alasan: 'Badannya lebih pendek sehingga mudah kembung kalau kebanyakan makan.', mirip: 'halfmoon'),
];

Jenis jenisById(String id) => jenisList.firstWhere((j) => j.id == id, orElse: () => jenisList.firstWhere((j) => j.id == 'koi'));

class Penyakit {
  final String id, nama, sebab, gejala, tangani;
  final String? obat;
  const Penyakit(this.id, this.nama, this.obat, this.sebab, this.gejala, this.tangani);
}

const penyakitList = <Penyakit>[
  Penyakit('siripbusuk', 'Sirip busuk', 'obat_sirip', 'Air kotor terlalu lama.', 'Ujung sirip robek dan menghitam.', 'Ganti sebagian air, beri obat sirip, dan jaga air tetap bersih.'),
  Penyakit('whitespot', 'White spot', 'obat_ws', 'Parasit yang berkembang saat suhu turun atau air kotor.', 'Bintik putih kecil seperti garam di badan.', 'Ganti sebagian air, beri obat white spot, dan pasang pemanas.'),
  Penyakit('kembung', 'Kembung', null, 'Diberi makan saat masih kenyang.', 'Perut membesar dan berenang miring.', 'Puasakan sekitar 1 hari, lalu beri makan sedikit-sedikit.'),
  Penyakit('stres', 'Stres', 'ketapang', 'Akuarium sempit, bosan, atau melihat jantan lain.', 'Warna pudar dan sering bersembunyi.', 'Tambah dekorasi, ajak bermain, dan beri daun ketapang.'),
  Penyakit('luka', 'Luka', 'obat_luka', 'Tergores dekorasi tajam atau bertarung.', 'Sirip sobek dan sisik hilang.', 'Singkirkan benda tajam, lalu beri obat luka.'),
  Penyakit('lemas', 'Lemas', null, 'Terlalu lama tidak diberi makan.', 'Diam di dasar dan warnanya pudar.', 'Beri makan sekarang dan jaga jadwal makan.'),
];
Penyakit penyakitById(String id) => penyakitList.firstWhere((p) => p.id == id);

enum Kat { pakan, perawatan, peralatan, dekor }

class Item {
  final String id, nama, ket, art;
  final int harga, isi;
  final Kat kat;
  final double kenyang, kesehatan, mood, tumbuh;
  const Item(this.id, this.nama, this.ket, this.harga, this.kat, this.art,
      {this.isi = 1, this.kenyang = 0, this.kesehatan = 0, this.mood = 0, this.tumbuh = 0});
  bool get alat => kat == Kat.peralatan;
  bool get dekor => kat == Kat.dekor;
  bool get pakan => kat == Kat.pakan;
}

const itemList = <Item>[
  Item('pelet', 'Pelet cupang', '5 porsi harian', 40, Kat.pakan, 'pelet', isi: 5, kenyang: 30),
  Item('cacing', 'Cacing sutera', '+ kesehatan', 45, Kat.pakan, 'cacing', isi: 3, kenyang: 35, kesehatan: 8),
  Item('jentik', 'Jentik', '+ mood', 40, Kat.pakan, 'jentik', isi: 3, kenyang: 30, mood: 12),
  Item('artemia', 'Artemia', 'cepat dewasa', 70, Kat.pakan, 'artemia', isi: 3, kenyang: 25, mood: 15, tumbuh: 12),
  Item('kondisioner', 'Kondisioner', 'siapkan air baru', 65, Kat.perawatan, 'kondisioner', isi: 3),
  Item('obat_sirip', 'Obat sirip', 'sembuhkan sirip busuk', 60, Kat.perawatan, 'obat'),
  Item('obat_ws', 'Obat white spot', 'sembuhkan white spot', 75, Kat.perawatan, 'obat'),
  Item('obat_luka', 'Obat luka', 'sembuhkan luka', 55, Kat.perawatan, 'obat'),
  Item('ketapang', 'Daun ketapang', 'redakan stres', 30, Kat.perawatan, 'ketapang'),
  Item('pemanas', 'Pemanas', 'cegah white spot di semua wadah', 200, Kat.peralatan, 'pemanas'),
  Item('tanaman', 'Tanaman air', '+ mood, tempat sembunyi', 80, Kat.dekor, 'tanaman'),
  Item('gua', 'Gua batu', '+ mood, tempat teduh', 120, Kat.dekor, 'gua'),
];
Item itemById(String id) => itemList.firstWhere((i) => i.id == id);

/// Wadah tempat satu ekor cupang tinggal. Bisa di-upgrade per ikan.
class Wadah {
  final String nama, liter, ket;
  final int harga;
  final double kotor, mood;
  final bool kaca, mesin;
  const Wadah(this.nama, this.liter, this.harga, this.kotor, this.ket, {this.mood = 0, this.kaca = false, this.mesin = false});
}

const wadahList = <Wadah>[
  Wadah('Toples kecil', '1 L', 0, 1.7, 'Wadah awal, air cepat kotor'),
  Wadah('Toples besar', '3 L', 150, 1.35, 'Air lebih awet'),
  Wadah('Akuarium mini', '10 L', 400, 1.0, 'Kaca bening, cupang lebih leluasa', mood: .3, kaca: true),
  Wadah('Akuarium + filter', '20 L', 900, .65, 'Filter menyaring kotoran', mood: .6, kaca: true, mesin: true),
  Wadah('Aquascape bermesin', '40 L', 1800, .4, 'Filter, lampu & pemanas bawaan', mood: 1, kaca: true, mesin: true),
];

/// Perabot tempat wadah ditaruh. Menentukan jumlah slot.
class Rak {
  final String nama, ket;
  final int harga, kolom, baris;
  const Rak(this.nama, this.harga, this.kolom, this.baris, this.ket);
  int get slot => kolom * baris;
}

const rakList = <Rak>[
  Rak('Meja kayu', 0, 2, 1, 'Muat 2 wadah'),
  Rak('Rak 2 tingkat', 350, 2, 2, 'Muat 4 wadah'),
  Rak('Rak 3 tingkat', 900, 3, 2, 'Muat 6 wadah'),
  Rak('Rak besar', 2000, 3, 3, 'Muat 9 wadah'),
];

class GameInfo {
  final String id, nama, ket, hadiah;
  const GameInfo(this.id, this.nama, this.ket, this.hadiah);
}

const games = <GameInfo>[
  GameInfo('gelembung', 'Pecah Gelembung', 'Ketuk 12 dalam 20 detik', '+20'),
  GameInfo('pelet', 'Tangkap Pelet', 'Tangkap 10 pelet', '+30'),
  GameInfo('sirip', 'Tebak Sirip', 'Tebak jenis dari foto', '+25'),
  GameInfo('buru', 'Buru Jentik', 'Kejar jentik, hindari sampah', 'Skor'),
  GameInfo('kontes', 'Kontes Cupang', 'Kembangkan sirip tepat di ketukan', 'Skor'),
];

const bonusLogin = [5, 5, 10, 10, 20, 25, 50];

const levels = [
  (0, 'Pemula Akuarium'),
  (60, 'Sahabat Sirip'),
  (200, 'Perawat Telaten'),
  (450, 'Ahli Cupang'),
  (900, 'Master Betta'),
];

const tips = [
  'Ganti air tiap 3 hari',
  'Beri makan 1–2 kali sehari',
  'Endapkan air keran semalam',
  'Satu akuarium, satu jantan',
  'Tutup akuariumnya',
  'Daun ketapang bikin air sehat',
];

const fakta = [
  'Cupang bisa mengambil napas langsung dari permukaan air lewat organ labirin.',
  'Cupang jantan membuat sarang busa di permukaan air untuk telurnya.',
  'Warna cupang bisa memudar saat stres dan kembali cerah saat sehat.',
  'Cupang bisa mengenali pemiliknya dan mendekat saat diberi makan.',
  'Crowntail pertama kali dikembangkan di Indonesia.',
];

class Panduan {
  final String id, judul, isi, ikon;
  const Panduan(this.id, this.ikon, this.judul, this.isi);
}

const panduanList = [
  Panduan('lepas', 'leaf', 'Jangan lepas ke alam', 'Cupang peliharaan jangan dibuang ke sungai atau selokan. Ia bisa mati atau mengganggu ikan asli. Kalau tidak sanggup merawat, berikan ke teman atau komunitas penghobi.'),
  Panduan('akuarium', 'tank', 'Akuarium', 'Siapkan minimal 20 L untuk satu cupang, beri tutup karena cupang bisa melompat, dan letakkan jauh dari sinar matahari langsung.'),
  Panduan('air', 'thermo', 'Air & suhu', 'Suhu ideal 25–28 °C dengan pH mendekati netral. Endapkan air keran semalam atau pakai kondisioner. Ganti 25–30% air tiap 2–3 hari, jangan dikuras habis.'),
  Panduan('pakan', 'bowl', 'Pakan', 'Beri makan 1–2 kali sehari, sebanyak yang habis dalam 2 menit. Selingi pelet dengan cacing sutera, jentik, atau artemia. Sisa pakan bikin air cepat kotor.'),
  Panduan('jantan', 'heart', 'Jantan & betina', 'Jantan pasti bertarung kalau disatukan, jadi setiap jantan butuh wadah sendiri. Itu sebabnya penjual cupang memajang ikannya di toples terpisah. Betina juga bisa agresif.'),
  Panduan('tanda', 'warn', 'Tanda cupang sakit', 'Sirip robek atau menghitam, bintik putih, perut membesar, warna pudar, malas bergerak, atau terus diam di dasar.'),
];
