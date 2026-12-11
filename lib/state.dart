import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

final _rnd = Random();
String todayStr([DateTime? d]) => (d ?? DateTime.now()).toIso8601String().substring(0, 10);
String yesterdayStr() => todayStr(DateTime.now().subtract(const Duration(days: 1)));

class Ikan {
  int id;
  String nama, jenis, kelamin;
  double umur, tumbuh, kenyang, kesehatan, mood;
  String? sakit;
  int puasa, kembungHit;
  bool bertarung;
  int capek;

  Ikan({
    required this.id,
    required this.nama,
    required this.jenis,
    required this.kelamin,
    this.umur = 0,
    this.tumbuh = 30,
    this.kenyang = 75,
    this.kesehatan = 92,
    this.mood = 75,
    this.sakit,
    this.puasa = 0,
    this.kembungHit = 0,
    this.bertarung = false,
    this.capek = 0,
  });

  int get hari => (umur / 24).floor() + 1;
  String get tahap {
    final t = umur + tumbuh;
    return t < 24 ? 'Burayak' : t < 72 ? 'Remaja' : t < 600 ? 'Dewasa' : 'Tua';
  }

  bool get dewasa => tahap == 'Dewasa' || tahap == 'Tua';

  Map<String, dynamic> toJson() => {
        'id': id, 'nama': nama, 'jenis': jenis, 'kelamin': kelamin, 'umur': umur, 'tumbuh': tumbuh,
        'kenyang': kenyang, 'kesehatan': kesehatan, 'mood': mood, 'sakit': sakit, 'puasa': puasa,
        'kembungHit': kembungHit, 'bertarung': bertarung, 'capek': capek,
      };
  factory Ikan.fromJson(Map<String, dynamic> j) => Ikan(
        id: (j['id'] as num).toInt(),
        nama: j['nama'] as String,
        jenis: j['jenis'] as String,
        kelamin: (j['kelamin'] ?? 'jantan') as String,
        umur: (j['umur'] as num? ?? 0).toDouble(),
        tumbuh: (j['tumbuh'] as num? ?? 30).toDouble(),
        kenyang: (j['kenyang'] as num? ?? 75).toDouble(),
        kesehatan: (j['kesehatan'] as num? ?? 92).toDouble(),
        mood: (j['mood'] as num? ?? 75).toDouble(),
        sakit: j['sakit'] as String?,
        puasa: (j['puasa'] as num? ?? 0).toInt(),
        kembungHit: (j['kembungHit'] as num? ?? 0).toInt(),
        bertarung: j['bertarung'] == true,
        capek: (j['capek'] as num? ?? 0).toInt(),
      );
}

class Kenangan {
  final String nama, jenis, sebab;
  final int hari, t;
  Kenangan(this.nama, this.jenis, this.hari, this.sebab, this.t);
  Map<String, dynamic> toJson() => {'nama': nama, 'jenis': jenis, 'hari': hari, 'sebab': sebab, 't': t};
  factory Kenangan.fromJson(Map<String, dynamic> j) =>
      Kenangan(j['nama'] as String, j['jenis'] as String, (j['hari'] as num).toInt(), j['sebab'] as String, (j['t'] as num).toInt());
}

class Riwayat {
  final int t, j;
  final String ket;
  Riwayat(this.t, this.ket, this.j);
  Map<String, dynamic> toJson() => {'t': t, 'ket': ket, 'j': j};
  factory Riwayat.fromJson(Map<String, dynamic> m) => Riwayat((m['t'] as num).toInt(), m['ket'] as String, (m['j'] as num).toInt());
}

/// Seluruh progres pemain. Disimpan sebagai JSON di perangkat (shared_preferences)
/// dan bisa diekspor/impor ke file.
class AppState extends ChangeNotifier {
  static const _key = 'finly_v1';
  static final AppState i = AppState._();
  AppState._();

  // ---- data ----
  bool onboarded = false;
  String nama = 'Nara';
  int koin = 240, xp = 60, energi = 5, energiT = 0, nid = 1;
  List<Ikan> ikan = [];
  int tank = 1;
  double air = 90;
  int lastAir = 0, ketapangJam = 0;
  Set<String> alat = {}, dekor = {};
  Map<String, int> inv = {'pelet': 5, 'kondisioner': 3};
  List<Kenangan> kenangan = [];
  Set<String> favorit = {}, koleksi = {};
  bool gratis = true, tutorial = true;
  List<Riwayat> riwayat = [];
  // misi harian
  String misiTgl = '';
  int mMakan = 0, mGanti = 0, mMain = 0, mMenang = 0;
  Set<String> mKlaim = {};
  // login harian (lampion)
  String loginTgl = '';
  int streak = 0;
  bool loginKlaim = false;
  // rentetan rawat
  String rawatTgl = '';
  int rawatN = 0;
  // opsi
  bool suara = true, demo = true, pengingat = true;
  String jamIngat = '19.00';
  Map<String, int> best = {};
  int last = 0;
  double acc = 0;
  String? pendingMati;
  bool tundaCheckIn = false; // tidak disimpan

  Timer? _timer;
  SharedPreferences? _prefs;

  // ---------------- simpan & muat ----------------
  Map<String, dynamic> toJson() => {
        'v': 1, 'onboarded': onboarded, 'nama': nama, 'koin': koin, 'xp': xp, 'energi': energi, 'energiT': energiT, 'nid': nid,
        'ikan': ikan.map((f) => f.toJson()).toList(), 'tank': tank, 'air': air, 'lastAir': lastAir, 'ketapangJam': ketapangJam,
        'alat': alat.toList(), 'dekor': dekor.toList(), 'inv': inv, 'kenangan': kenangan.map((k) => k.toJson()).toList(),
        'favorit': favorit.toList(), 'koleksi': koleksi.toList(), 'gratis': gratis, 'tutorial': tutorial,
        'riwayat': riwayat.map((r) => r.toJson()).toList(),
        'misi': {'tgl': misiTgl, 'makan': mMakan, 'ganti': mGanti, 'main': mMain, 'menang': mMenang, 'klaim': mKlaim.toList()},
        'login': {'tgl': loginTgl, 'streak': streak, 'klaim': loginKlaim},
        'rawat': {'tgl': rawatTgl, 'n': rawatN},
        'opsi': {'suara': suara, 'demo': demo, 'pengingat': pengingat, 'jamIngat': jamIngat},
        'best': best, 'last': last, 'acc': acc,
      };

  void fromJson(Map<String, dynamic> j) {
    List<String> ls(dynamic v) => (v as List? ?? []).map((e) => e.toString()).toList();
    onboarded = j['onboarded'] == true;
    nama = (j['nama'] ?? 'Nara') as String;
    koin = (j['koin'] as num? ?? 240).toInt();
    xp = (j['xp'] as num? ?? 60).toInt();
    energi = (j['energi'] as num? ?? 5).toInt();
    energiT = (j['energiT'] as num? ?? 0).toInt();
    nid = (j['nid'] as num? ?? 1).toInt();
    ikan = (j['ikan'] as List? ?? []).map((e) => Ikan.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    tank = (j['tank'] as num? ?? 1).toInt();
    air = (j['air'] as num? ?? 90).toDouble();
    lastAir = (j['lastAir'] as num? ?? 0).toInt();
    ketapangJam = (j['ketapangJam'] as num? ?? 0).toInt();
    alat = ls(j['alat']).toSet();
    dekor = ls(j['dekor']).toSet();
    inv = Map<String, dynamic>.from(j['inv'] as Map? ?? {}).map((k, v) => MapEntry(k, (v as num).toInt()));
    kenangan = (j['kenangan'] as List? ?? []).map((e) => Kenangan.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    favorit = ls(j['favorit']).toSet();
    koleksi = ls(j['koleksi']).toSet();
    gratis = j['gratis'] != false;
    tutorial = j['tutorial'] != false;
    riwayat = (j['riwayat'] as List? ?? []).map((e) => Riwayat.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    final m = Map<String, dynamic>.from(j['misi'] as Map? ?? {});
    misiTgl = (m['tgl'] ?? '') as String;
    mMakan = (m['makan'] as num? ?? 0).toInt();
    mGanti = (m['ganti'] as num? ?? 0).toInt();
    mMain = (m['main'] as num? ?? 0).toInt();
    mMenang = (m['menang'] as num? ?? 0).toInt();
    mKlaim = ls(m['klaim']).toSet();
    final l = Map<String, dynamic>.from(j['login'] as Map? ?? {});
    loginTgl = (l['tgl'] ?? '') as String;
    streak = (l['streak'] as num? ?? 0).toInt();
    loginKlaim = l['klaim'] == true;
    final r = Map<String, dynamic>.from(j['rawat'] as Map? ?? {});
    rawatTgl = (r['tgl'] ?? '') as String;
    rawatN = (r['n'] as num? ?? 0).toInt();
    final o = Map<String, dynamic>.from(j['opsi'] as Map? ?? {});
    suara = o['suara'] != false;
    demo = o['demo'] != false;
    pengingat = o['pengingat'] != false;
    jamIngat = (o['jamIngat'] ?? '19.00') as String;
    best = Map<String, dynamic>.from(j['best'] as Map? ?? {}).map((k, v) => MapEntry(k, (v as num).toInt()));
    last = (j['last'] as num? ?? DateTime.now().millisecondsSinceEpoch).toInt();
    acc = (j['acc'] as num? ?? 0).toDouble();
  }

  void _fresh() {
    fromJson({});
    final now = DateTime.now().millisecondsSinceEpoch;
    energiT = now;
    last = now;
    favorit = {'koi'};
    inv = {'pelet': 5, 'kondisioner': 3};
    riwayat = [Riwayat(now, 'Bonus pendaftaran', 240)];
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_key);
    if (raw == null) {
      _fresh();
    } else {
      try {
        fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
      } catch (_) {
        _fresh();
      }
    }
    catchUp();
    _cekHarian();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (catchUp() > 0 || energi < 5) notifyListeners();
    });
    notifyListeners();
  }

  void save() {
    last = DateTime.now().millisecondsSinceEpoch;
    _prefs?.setString(_key, jsonEncode(toJson()));
    notifyListeners();
  }

  String exportJson() => const JsonEncoder.withIndent(' ').convert(toJson());

  bool importJson(String text) {
    try {
      final m = Map<String, dynamic>.from(jsonDecode(text) as Map);
      if (!m.containsKey('koin') || !m.containsKey('ikan')) return false;
      fromJson(m);
      onboarded = true;
      catchUp();
      save();
      return true;
    } catch (_) {
      return false;
    }
  }

  void reset() {
    _fresh();
    save();
  }

  // ---------------- waktu & simulasi ----------------
  int get detikPerJam => demo ? 60 : 3600;
  Tank get tankNow => tanks[tank];

  /// Menjalankan simulasi per jam untuk waktu yang terlewat. Mengembalikan jumlah jam yang disimulasikan.
  int catchUp() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (last == 0) last = now;
    acc += (now - last) / 1000 / detikPerJam;
    final n = min(300, acc.floor());
    acc -= acc.floor();
    for (var k = 0; k < n; k++) {
      _simJam();
    }
    final per = (demo ? 120 : 1800) * 1000;
    while (energi < 5 && now - energiT > per) {
      energi++;
      energiT += per;
    }
    if (energi >= 5) energiT = now;
    last = now;
    if (n > 0) save();
    return n;
  }

  int get detikEnergi {
    if (energi >= 5) return 0;
    final per = (demo ? 120 : 1800);
    final lewat = (DateTime.now().millisecondsSinceEpoch - energiT) ~/ 1000;
    return max(0, per - lewat);
  }

  void _simJam() {
    if (ikan.isEmpty) return;
    final t = tankNow;
    final padat = ikan.length / t.muat;
    for (final f in ikan) {
      f.umur++;
      f.kenyang = max(0.0, f.kenyang - 4.5);
      f.mood = (f.mood - 1.6 - (padat > 1 ? 3 : 0) + (dekor.isNotEmpty ? 0.8 : 0) + (tank == 4 ? 0.6 : 0)).clamp(0, 100).toDouble();
      if (f.puasa > 0) {
        f.puasa--;
        if (f.puasa == 0 && f.sakit == 'kembung') f.sakit = null;
      }
      double dmg = 0;
      if (f.kenyang < 15) dmg += 2.5;
      if (air < 25) dmg += 2;
      if (f.sakit != null && f.sakit != 'lemas') dmg += f.sakit == 'stres' ? 0.8 : 1.6;
      if (dmg == 0 && f.kenyang >= 30 && air >= 50) f.kesehatan = min(100.0, f.kesehatan + 1.5);
      f.kesehatan = max(0.0, f.kesehatan - dmg);
      if (f.sakit == null) {
        if (air < 35 && _rnd.nextDouble() < 0.1) {
          f.sakit = 'siripbusuk';
        } else if (!alat.contains('pemanas') && air < 50 && _rnd.nextDouble() < 0.035) {
          f.sakit = 'whitespot';
        } else if (f.mood < 25 && _rnd.nextDouble() < 0.08) {
          f.sakit = 'stres';
        } else if (f.kenyang < 10 && _rnd.nextDouble() < 0.2) {
          f.sakit = 'lemas';
        }
      }
      if (f.sakit == 'lemas' && f.kenyang > 40) f.sakit = null;
    }
    final jantan = ikan.where((f) => f.kelamin == 'jantan').toList();
    if (jantan.length >= 2 && !alat.contains('sekat')) {
      for (final f in jantan) {
        f.kesehatan = max(0.0, f.kesehatan - 6);
        if (f.sakit == null || f.sakit == 'stres') f.sakit = 'luka';
        f.bertarung = true;
      }
    }
    double kotor = 2.4 * t.kotor * max(1.0, ikan.length * 0.7);
    if (alat.contains('filter')) kotor *= 0.6;
    if (ketapangJam > 0) {
      kotor *= 0.6;
      ketapangJam--;
    }
    air = max(0.0, air - kotor);
    for (final f in ikan.where((f) => f.kesehatan <= 0).toList()) {
      _mati(f);
    }
  }

  void _mati(Ikan f) {
    final sebab = f.bertarung && f.sakit == 'luka'
        ? 'luka parah karena bertarung dengan jantan lain'
        : f.sakit != null
            ? '${penyakitById(f.sakit!).nama.toLowerCase()} yang tidak diobati'
            : f.kenyang < 15
                ? 'terlalu lama kelaparan'
                : 'air terlalu lama tidak dibersihkan';
    kenangan.insert(0, Kenangan(f.nama, f.jenis, f.hari, sebab, DateTime.now().millisecondsSinceEpoch));
    ikan.remove(f);
    pendingMati = '${f.nama} meninggal karena $sebab.';
  }

  // ---------------- harian ----------------
  void _cekHarian() {
    final t = todayStr();
    if (misiTgl != t) {
      misiTgl = t;
      mMakan = mGanti = mMain = mMenang = 0;
      mKlaim = {};
    }
    if (loginTgl != t) {
      streak = loginTgl == yesterdayStr() ? min(7, streak + 1) : 1;
      loginTgl = t;
      loginKlaim = false;
    }
  }

  bool get perluCheckIn {
    _cekHarian();
    return onboarded && !loginKlaim;
  }

  int klaimLogin() {
    _cekHarian();
    if (loginKlaim) return 0;
    final b = bonusLogin[streak < 1 ? 0 : (streak > 7 ? 6 : streak - 1)];
    addKoin(b, 'Lampion harian hari ke-$streak');
    loginKlaim = true;
    save();
    return b;
  }

  void _catatRawat() {
    final t = todayStr();
    if (rawatTgl == t) return;
    rawatN = rawatTgl == yesterdayStr() ? rawatN + 1 : 1;
    rawatTgl = t;
  }

  void addKoin(int j, String ket) {
    koin += j;
    riwayat.insert(0, Riwayat(DateTime.now().millisecondsSinceEpoch, ket, j));
    if (riwayat.length > 40) riwayat = riwayat.sublist(0, 40);
  }

  (int, String, int?) get level {
    var idx = 0;
    for (var k = 0; k < levels.length; k++) {
      if (xp >= levels[k].$1) idx = k;
    }
    final next = idx + 1 < levels.length ? levels[idx + 1].$1 : null;
    return (idx + 1, levels[idx].$2, next);
  }

  // ---------------- aksi ----------------
  Ikan? ikanById(int id) {
    for (final f in ikan) {
      if (f.id == id) return f;
    }
    return null;
  }

  int hargaAdopsi(Jenis j) => gratis ? 0 : j.harga;
  bool get akuariumPenuh => ikan.length >= tankNow.muat;
  bool perluSekat(Jenis j) => j.jantan && ikan.any((f) => f.kelamin == 'jantan') && !alat.contains('sekat');

  Ikan adopsi(Jenis j, String namaIkan) {
    final h = hargaAdopsi(j);
    if (h > 0) addKoin(-h, 'Pelihara ${j.nama}');
    final f = Ikan(id: nid++, nama: namaIkan.trim().isEmpty ? 'Mochi' : namaIkan.trim(), jenis: j.id, kelamin: j.kelamin);
    ikan.add(f);
    gratis = false;
    koleksi.add(j.id);
    xp += 10;
    save();
    return f;
  }

  List<String> get pakanTersedia => itemList.where((i) => i.pakan && (inv[i.id] ?? 0) > 0).map((i) => i.id).toList();

  String beriMakan(Ikan f, String itemId) {
    final it = itemById(itemId);
    if (f.sakit == 'kembung') {
      f.puasa = max(f.puasa, 12);
      save();
      return '${f.nama} sedang kembung, harus puasa dulu';
    }
    inv[itemId] = (inv[itemId] ?? 0) - 1;
    String msg;
    if (f.kenyang > 85) {
      air = max(0.0, air - 8);
      f.kembungHit++;
      if (f.kembungHit >= 2) {
        f.sakit = 'kembung';
        f.puasa = 24;
        f.kembungHit = 0;
        msg = '${f.nama} kembung! Puasakan sehari';
      } else {
        msg = '${f.nama} masih kenyang…';
      }
    } else {
      f.kembungHit = 0;
      msg = '${f.nama} makan dengan lahap';
    }
    f.kenyang = min(100.0, f.kenyang + it.kenyang);
    f.kesehatan = min(100.0, f.kesehatan + it.kesehatan);
    f.mood = min(100.0, f.mood + it.mood + 3);
    f.tumbuh += it.tumbuh;
    if (f.sakit == 'lemas' && f.kenyang > 40) f.sakit = null;
    air = max(0.0, air - 2);
    _cekHarian();
    mMakan++;
    _catatRawat();
    xp += 2;
    save();
    return msg;
  }

  String? gantiAir() {
    if ((inv['kondisioner'] ?? 0) <= 0) return null;
    String msg = 'Air akuarium lebih jernih';
    if (lastAir > 0 && (DateTime.now().millisecondsSinceEpoch - lastAir) / 1000 / detikPerJam < 6) {
      msg = 'Terlalu sering ganti air, cupang stres';
      for (final f in ikan) {
        f.mood = max(0.0, f.mood - 12);
      }
    }
    inv['kondisioner'] = (inv['kondisioner'] ?? 0) - 1;
    air = min(100.0, air + 45);
    lastAir = DateTime.now().millisecondsSinceEpoch;
    _cekHarian();
    mGanti++;
    _catatRawat();
    xp += 2;
    save();
    return msg;
  }

  String beriObat(Ikan f, String k) {
    inv[k] = (inv[k] ?? 0) - 1;
    final cocok = f.sakit != null && penyakitById(f.sakit!).obat == k;
    String msg;
    if (cocok && (f.sakit == 'siripbusuk' || f.sakit == 'whitespot') && air < 60) {
      msg = 'Obat kurang bekerja di air kotor. Ganti air dulu';
    } else if (cocok) {
      msg = '${f.nama} sembuh dari ${penyakitById(f.sakit!).nama.toLowerCase()}!';
      f.sakit = null;
      f.bertarung = false;
      f.kesehatan = min(100.0, f.kesehatan + 18);
      xp += 15;
      _catatRawat();
    } else if (k == 'ketapang') {
      ketapangJam = 24;
      f.mood = min(100.0, f.mood + 8);
      msg = 'Daun ketapang dimasukkan, air lebih awet';
    } else {
      msg = 'Obat tidak berpengaruh. Cek penyakitnya di Panduan';
    }
    save();
    return msg;
  }

  String cermin(Ikan f) {
    final now = DateTime.now().millisecondsSinceEpoch;
    String msg;
    if (f.capek > 0 && (now - f.capek) / 1000 / detikPerJam < 4) {
      f.mood = max(0.0, f.mood - 4);
      msg = '${f.nama} capek, nanti lagi ya';
    } else {
      f.mood = min(100.0, f.mood + 15);
      f.capek = now;
      msg = '${f.nama} mengembangkan sirip!';
    }
    save();
    return msg;
  }

  String elus(Ikan f) {
    f.mood = min(100.0, f.mood + 5);
    save();
    return '${f.nama} mendekat ke kaca';
  }

  bool punya(Item it) => it.alat ? alat.contains(it.id) : it.dekor ? dekor.contains(it.id) : false;

  String? beli(Item it) {
    if (koin < it.harga) return null;
    addKoin(-it.harga, 'Beli ${it.nama}');
    if (it.alat) {
      alat.add(it.id);
      if (it.id == 'sekat') {
        for (final f in ikan) {
          f.bertarung = false;
        }
      }
    } else if (it.dekor) {
      dekor.add(it.id);
      for (final f in ikan) {
        f.mood = min(100.0, f.mood + 10);
      }
    } else {
      inv[it.id] = (inv[it.id] ?? 0) + it.isi;
    }
    save();
    return '${it.nama} dibeli';
  }

  String? upgradeTank() {
    if (tank >= tanks.length - 1) return null;
    final n = tanks[tank + 1];
    if (koin < n.harga) return null;
    addKoin(-n.harga, 'Upgrade ${n.nama}');
    tank++;
    air = min(100.0, air + 20);
    save();
    return 'Akuarium di-upgrade ke ${n.nama}!';
  }

  void toggleFavorit(String id) {
    favorit.contains(id) ? favorit.remove(id) : favorit.add(id);
    save();
  }

  bool pakaiEnergi() {
    catchUp();
    if (energi <= 0) return false;
    if (energi == 5) energiT = DateTime.now().millisecondsSinceEpoch;
    energi--;
    save();
    return true;
  }

  /// Mengembalikan koin yang didapat.
  int selesaiMain(String gameId, bool menang, int skor) {
    _cekHarian();
    mMain++;
    final g = games.firstWhere((x) => x.id == gameId);
    var k = 0;
    if (gameId == 'buru') {
      k = (skor / 12).round();
    } else if (gameId == 'kontes') {
      k = (skor / 120).round();
    } else if (menang) {
      k = int.parse(g.hadiah.substring(1));
    }
    if (k > 0) addKoin(k, '${menang ? 'Menang' : 'Main'} ${g.nama}');
    if (menang) {
      mMenang++;
      xp += 10;
    } else {
      xp += 3;
    }
    if (skor > (best[gameId] ?? 0)) best[gameId] = skor;
    save();
    return k;
  }

  List<(String, String, int, int, int)> get misiList => [
        ('makan', 'Beri makan 2 kali', mMakan, 2, 20),
        ('ganti', 'Ganti air 1 kali', mGanti, 1, 15),
        ('main', 'Main 3 mini game', mMain, 3, 30),
        ('menang', 'Menang 2 ronde', mMenang, 2, 30),
      ];

  int klaimMisi(String k) {
    _cekHarian();
    final m = misiList.firstWhere((x) => x.$1 == k);
    if (mKlaim.contains(k) || m.$3 < m.$4) return 0;
    mKlaim.add(k);
    addKoin(m.$5, 'Bonus misi: ${m.$2}');
    save();
    return m.$5;
  }

  String? ambilPesanMati() {
    final p = pendingMati;
    pendingMati = null;
    return p;
  }
}

final app = AppState.i;
