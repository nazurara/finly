import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

final _rnd = Random();
String todayStr([DateTime? d]) => (d ?? DateTime.now()).toIso8601String().substring(0, 10);
String yesterdayStr() => todayStr(DateTime.now().subtract(const Duration(days: 1)));
int _now() => DateTime.now().millisecondsSinceEpoch;

class Ikan {
  int id;
  String nama, jenis, kelamin;
  double umur, tumbuh, kenyang, kesehatan, mood;
  String? sakit;
  int puasa, kembungHit, capek;
  // tempat tinggal
  int wadah, slot;
  double air;
  int lastAir, ketapangJam;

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
    this.capek = 0,
    this.wadah = 0,
    this.slot = 0,
    this.air = 92,
    this.lastAir = 0,
    this.ketapangJam = 0,
  });

  int get hari => (umur / 24).floor() + 1;
  String get tahap {
    final t = umur + tumbuh;
    return t < 24 ? 'Burayak' : t < 72 ? 'Remaja' : t < 600 ? 'Dewasa' : 'Tua';
  }

  bool get dewasa => tahap == 'Dewasa' || tahap == 'Tua';
  Wadah get w => wadahList[wadah.clamp(0, wadahList.length - 1).toInt()];

  Map<String, dynamic> toJson() => {
        'id': id, 'nama': nama, 'jenis': jenis, 'kelamin': kelamin, 'umur': umur, 'tumbuh': tumbuh,
        'kenyang': kenyang, 'kesehatan': kesehatan, 'mood': mood, 'sakit': sakit, 'puasa': puasa,
        'kembungHit': kembungHit, 'capek': capek, 'wadah': wadah, 'slot': slot, 'air': air,
        'lastAir': lastAir, 'ketapangJam': ketapangJam,
      };

  factory Ikan.fromJson(Map<String, dynamic> j, {double airLama = 90, int wadahLama = 0, int slotLama = 0}) => Ikan(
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
        capek: (j['capek'] as num? ?? 0).toInt(),
        wadah: (j['wadah'] as num? ?? wadahLama).toInt(),
        slot: (j['slot'] as num? ?? slotLama).toInt(),
        air: (j['air'] as num? ?? airLama).toDouble(),
        lastAir: (j['lastAir'] as num? ?? 0).toInt(),
        ketapangJam: (j['ketapangJam'] as num? ?? 0).toInt(),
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

/// Seluruh progres pemain. Setiap akun punya progresnya sendiri:
/// tamu disimpan di perangkat, akun email/Google disimpan di perangkat
/// sekaligus di Firestore (lewat [cloudSimpan]).
class AppState extends ChangeNotifier {
  static const _keySesi = 'finly_sesi';
  static const _keyPrefix = 'finly_v2_';
  static const _keyV2Lama = 'finly_v2';
  static const _keyV1Lama = 'finly_v1';

  /// Dipasang oleh cloud.dart. Dipanggil setiap progres akun login disimpan.
  static void Function(String uid, Map<String, dynamic> data)? cloudSimpan;
  static final AppState i = AppState._();
  AppState._();

  // ---- akun ----
  bool introDone = false;
  String akunJenis = ''; // '' belum memilih, 'tamu', 'email', 'google'
  String akunEmail = '';
  String uid = '';

  // ---- data ----
  String nama = '';
  // Profil: foto (id jenis cupang, kosong = inisial), warna latar, dan motto.
  String avatar = '', motto = '';
  int avaWarna = 0;
  int koin = 0, xp = 0, energi = 5, energiT = 0, nid = 1;
  List<Ikan> ikan = [];
  int rak = 0;
  Set<String> alat = {}, dekor = {};
  Map<String, int> inv = {'pelet': 5, 'kondisioner': 3};
  List<Kenangan> kenangan = [];
  Set<String> favorit = {}, koleksi = {};
  bool gratis = true, tutorial = true;
  List<Riwayat> riwayat = [];
  String misiTgl = '';
  int mMakan = 0, mGanti = 0, mMain = 0, mMenang = 0;
  Set<String> mKlaim = {};
  String loginTgl = '';
  int streak = 0;
  bool loginKlaim = false;
  String rawatTgl = '';
  int rawatN = 0;
  bool suara = true, pengingat = true;
  // Simulasi memakai waktu nyata (1 jam = 1 jam).
  final bool demo = false;
  String jamIngat = '19.00';
  Map<String, int> best = {};
  int last = 0;
  double acc = 0;

  // ---- tidak disimpan ----
  String? pendingMati;
  bool tundaCheckIn = false;
  Timer? _timer;
  SharedPreferences? _prefs;

  bool get masuk => akunJenis == 'email' || akunJenis == 'google';
  bool get tamu => akunJenis == 'tamu';
  bool get sudahPilihAkun => akunJenis.isNotEmpty;

  /// Nama yang tampil: nama pilihan pemain, atau bagian depan email, atau "Tamu".
  String get namaTampil {
    if (nama.trim().isNotEmpty) return nama.trim();
    if (masuk && akunEmail.contains('@')) return akunEmail.split('@').first;
    return 'Tamu';
  }

  // ---------------- simpan & muat ----------------
  Map<String, dynamic> toJson() => {
        'v': 2,
        'nama': nama, 'koin': koin, 'xp': xp, 'energi': energi, 'energiT': energiT, 'nid': nid,
        'ikan': ikan.map((f) => f.toJson()).toList(), 'rak': rak,
        'alat': alat.toList(), 'dekor': dekor.toList(), 'inv': inv, 'kenangan': kenangan.map((k) => k.toJson()).toList(),
        'favorit': favorit.toList(), 'koleksi': koleksi.toList(), 'gratis': gratis, 'tutorial': tutorial,
        'riwayat': riwayat.map((r) => r.toJson()).toList(),
        'misi': {'tgl': misiTgl, 'makan': mMakan, 'ganti': mGanti, 'main': mMain, 'menang': mMenang, 'klaim': mKlaim.toList()},
        'login': {'tgl': loginTgl, 'streak': streak, 'klaim': loginKlaim},
        'rawat': {'tgl': rawatTgl, 'n': rawatN},
        'opsi': {'suara': suara, 'pengingat': pengingat, 'jamIngat': jamIngat},
        'profil': {'avatar': avatar, 'warna': avaWarna, 'motto': motto},
        'best': best, 'last': last, 'acc': acc,
      };

  void fromJson(Map<String, dynamic> j) {
    List<String> ls(dynamic v) => (v as List? ?? []).map((e) => e.toString()).toList();
    nama = (j['nama'] ?? '') as String;
    if (nama == 'Nara') nama = ''; // nama contoh dari versi lama
    koin = (j['koin'] as num? ?? 0).toInt();
    xp = (j['xp'] as num? ?? 0).toInt();
    energi = (j['energi'] as num? ?? 5).toInt();
    energiT = (j['energiT'] as num? ?? 0).toInt();
    nid = (j['nid'] as num? ?? 1).toInt();
    // Simpanan versi 1 memakai satu akuarium bersama: ubah jadi wadah per ikan.
    final airLama = (j['air'] as num? ?? 90).toDouble();
    final tankLama = (j['tank'] as num? ?? 0).toInt();
    final wadahLama = tankLama <= 0 ? 0 : min(4, tankLama + 1);
    final daftar = (j['ikan'] as List? ?? []);
    ikan = [
      for (var k = 0; k < daftar.length; k++) Ikan.fromJson(Map<String, dynamic>.from(daftar[k] as Map), airLama: airLama, wadahLama: wadahLama, slotLama: k),
    ];
    rak = (j['rak'] as num? ?? (ikan.length > 2 ? 1 : 0)).toInt().clamp(0, rakList.length - 1).toInt();
    while (rakList[rak].slot < ikan.length && rak < rakList.length - 1) {
      rak++;
    }
    alat = ls(j['alat']).where((a) => a == 'pemanas').toSet();
    dekor = ls(j['dekor']).toSet();
    inv = Map<String, dynamic>.from(j['inv'] as Map? ?? {'pelet': 5, 'kondisioner': 3}).map((k, v) => MapEntry(k, (v as num).toInt()));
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
    pengingat = o['pengingat'] != false;
    jamIngat = (o['jamIngat'] ?? '19.00') as String;
    final pr = Map<String, dynamic>.from(j['profil'] as Map? ?? {});
    avatar = (pr['avatar'] ?? '') as String;
    avaWarna = (pr['warna'] as num? ?? 0).toInt();
    motto = (pr['motto'] ?? '') as String;
    best = Map<String, dynamic>.from(j['best'] as Map? ?? {}).map((k, v) => MapEntry(k, (v as num).toInt()));
    last = (j['last'] as num? ?? _now()).toInt();
    acc = (j['acc'] as num? ?? 0).toDouble();
  }

  void _fresh() {
    fromJson({});
    energiT = _now();
    last = _now();
    favorit = {'koi'};
    inv = {'pelet': 5, 'kondisioner': 3};
    riwayat = [];
  }

  /// Kunci penyimpanan progres untuk akun yang sedang aktif.
  String get _keyAkun => masuk && uid.isNotEmpty ? '$_keyPrefix$uid' : '${_keyPrefix}tamu';

  void _simpanSesi() {
    _prefs?.setString(_keySesi, jsonEncode({'introDone': introDone, 'akunJenis': akunJenis, 'akunEmail': akunEmail, 'uid': uid}));
  }

  bool _muatLokal(String key) {
    final raw = _prefs?.getString(key);
    if (raw == null) return false;
    try {
      fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final sesi = _prefs!.getString(_keySesi);
    if (sesi != null) {
      try {
        final m = Map<String, dynamic>.from(jsonDecode(sesi) as Map);
        introDone = m['introDone'] == true;
        akunJenis = (m['akunJenis'] ?? '') as String;
        akunEmail = (m['akunEmail'] ?? '') as String;
        uid = (m['uid'] ?? '') as String;
      } catch (_) {}
    } else {
      // Pindahkan data versi lama (satu progres untuk semua) menjadi progres tamu.
      final lama = _prefs!.getString(_keyV2Lama) ?? _prefs!.getString(_keyV1Lama);
      if (lama != null) {
        try {
          final m = Map<String, dynamic>.from(jsonDecode(lama) as Map);
          introDone = m['introDone'] == true || m['onboarded'] == true;
          if (introDone) akunJenis = 'tamu';
          _prefs!.setString('${_keyPrefix}tamu', lama);
        } catch (_) {}
      }
      _simpanSesi();
    }
    if (akunJenis.isEmpty || !_muatLokal(_keyAkun)) _fresh();
    catchUp();
    _cekHarian();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (catchUp() > 0 || energi < 5) notifyListeners();
    });
    notifyListeners();
  }

  void save() {
    last = _now();
    _simpanSesi();
    if (akunJenis.isNotEmpty) {
      final data = toJson();
      _prefs?.setString(_keyAkun, jsonEncode(data));
      if (masuk && uid.isNotEmpty) cloudSimpan?.call(uid, data);
    }
    notifyListeners();
  }

  String exportJson() => const JsonEncoder.withIndent(' ').convert(toJson());

  bool importJson(String text) {
    try {
      final m = Map<String, dynamic>.from(jsonDecode(text) as Map);
      if (!m.containsKey('koin') || !m.containsKey('ikan')) return false;
      fromJson(m);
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

  // ---------------- akun ----------------
  /// Ganti ke akun lain dan muat progres milik akun itu.
  /// [cloud] adalah progres akun dari Firestore (null kalau belum ada / gagal dibaca).
  /// Hasil: true kalau progres tamu dipindahkan ke akun baru ini.
  bool gantiAkun(String jenis, {String id = '', String email = '', Map<String, dynamic>? cloud, String namaAwal = ''}) {
    // Simpan dulu progres akun yang sedang aktif (kalau berpindah ke akun lain).
    final keyBaru = (jenis == 'email' || jenis == 'google') && id.isNotEmpty ? '$_keyPrefix$id' : '${_keyPrefix}tamu';
    if (akunJenis.isNotEmpty && keyBaru != _keyAkun) save();
    final dariTamu = tamu;
    final punyaTamu = dariTamu && (ikan.isNotEmpty || kenangan.isNotEmpty);
    final dataTamu = punyaTamu ? toJson() : null;

    akunJenis = jenis;
    akunEmail = email;
    uid = jenis == 'tamu' ? '' : id;
    introDone = true;

    var pindahTamu = false;
    final lokalOk = _muatLokal(_keyAkun);
    final lokalLast = lokalOk ? last : 0;
    if (cloud != null) {
      final cloudLast = (cloud['last'] as num? ?? 0).toInt();
      // Pakai yang paling baru: data di perangkat ini atau data di cloud.
      if (!lokalOk || cloudLast >= lokalLast) {
        try {
          fromJson(cloud);
        } catch (_) {
          if (!lokalOk) _fresh();
        }
      }
    } else if (!lokalOk) {
      if (dataTamu != null && jenis != 'tamu') {
        // Akun baru tanpa progres: bawa progres tamu supaya tidak hilang.
        fromJson(dataTamu);
        pindahTamu = true;
      } else {
        _fresh();
        if (namaAwal.isNotEmpty) nama = namaAwal;
      }
    }
    catchUp();
    _cekHarian();
    save();
    return pindahTamu;
  }

  void setAkun(String jenis, {String email = ''}) => gantiAkun(jenis, email: email);

  /// Keluar dari akun: progres tetap tersimpan, layar kembali ke pilihan login.
  void keluar() {
    if (akunJenis.isNotEmpty) save();
    akunJenis = '';
    akunEmail = '';
    uid = '';
    _fresh();
    _simpanSesi();
    notifyListeners();
  }

  // ---------------- waktu & simulasi ----------------
  int get detikPerJam => demo ? 60 : 3600;
  Rak get rakNow => rakList[rak];

  int catchUp() {
    final now = _now();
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
    final lewat = (_now() - energiT) ~/ 1000;
    return max(0, per - lewat);
  }

  bool _hangat(Ikan f) => alat.contains('pemanas') || f.wadah >= 4;

  void _simJam() {
    for (final f in ikan) {
      final w = f.w;
      f.umur++;
      f.kenyang = max(0.0, f.kenyang - 4.5);
      f.mood = (f.mood - 1.6 + (dekor.isNotEmpty ? 0.8 : 0) + w.mood).clamp(0, 100).toDouble();
      if (f.puasa > 0) {
        f.puasa--;
        if (f.puasa == 0 && f.sakit == 'kembung') f.sakit = null;
      }
      double dmg = 0;
      if (f.kenyang < 15) dmg += 2.5;
      if (f.air < 25) dmg += 2;
      if (f.sakit != null && f.sakit != 'lemas') dmg += f.sakit == 'stres' ? 0.8 : 1.6;
      if (dmg == 0 && f.kenyang >= 30 && f.air >= 50) f.kesehatan = min(100.0, f.kesehatan + 1.5);
      f.kesehatan = max(0.0, f.kesehatan - dmg);
      if (f.sakit == null) {
        if (f.air < 35 && _rnd.nextDouble() < 0.1) {
          f.sakit = 'siripbusuk';
        } else if (!_hangat(f) && f.air < 50 && _rnd.nextDouble() < 0.035) {
          f.sakit = 'whitespot';
        } else if (f.mood < 25 && _rnd.nextDouble() < 0.08) {
          f.sakit = 'stres';
        } else if (f.kenyang < 10 && _rnd.nextDouble() < 0.2) {
          f.sakit = 'lemas';
        }
      }
      if (f.sakit == 'lemas' && f.kenyang > 40) f.sakit = null;
      double kotor = 2.4 * w.kotor;
      if (f.ketapangJam > 0) {
        kotor *= 0.6;
        f.ketapangJam--;
      }
      f.air = max(0.0, f.air - kotor);
    }
    for (final f in ikan.where((f) => f.kesehatan <= 0).toList()) {
      _mati(f);
    }
  }

  void _mati(Ikan f) {
    final sebab = f.sakit != null
        ? '${penyakitById(f.sakit!).nama.toLowerCase()} yang tidak diobati'
        : f.kenyang < 15
            ? 'terlalu lama kelaparan'
            : 'air terlalu lama tidak dibersihkan';
    kenangan.insert(0, Kenangan(f.nama, f.jenis, f.hari, sebab, _now()));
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
    return masuk && !loginKlaim;
  }

  int klaimLogin() {
    _cekHarian();
    if (loginKlaim || !masuk) return 0;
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
    riwayat.insert(0, Riwayat(_now(), ket, j));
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

  // ---------------- rak & wadah ----------------
  Ikan? ikanById(int id) {
    for (final f in ikan) {
      if (f.id == id) return f;
    }
    return null;
  }

  Ikan? ikanDiSlot(int s) {
    for (final f in ikan) {
      if (f.slot == s) return f;
    }
    return null;
  }

  int? get slotKosong {
    for (var s = 0; s < rakNow.slot; s++) {
      if (ikanDiSlot(s) == null) return s;
    }
    return null;
  }

  bool get rakPenuh => slotKosong == null;

  /// Pindahkan ikan ke slot lain; kalau slot terisi, kedua ikan bertukar tempat.
  void pindah(int id, int keSlot) {
    final f = ikanById(id);
    if (f == null || keSlot < 0 || keSlot >= rakNow.slot || f.slot == keSlot) return;
    final lain = ikanDiSlot(keSlot);
    if (lain != null) lain.slot = f.slot;
    f.slot = keSlot;
    save();
  }

  String? upgradeRak() {
    if (rak >= rakList.length - 1) return null;
    final n = rakList[rak + 1];
    if (koin < n.harga) return null;
    addKoin(-n.harga, 'Upgrade ${n.nama}');
    rak++;
    save();
    return '${n.nama} terpasang! Sekarang muat ${n.slot} wadah';
  }

  String? upgradeWadah(Ikan f) {
    if (f.wadah >= wadahList.length - 1) return null;
    final n = wadahList[f.wadah + 1];
    if (koin < n.harga) return null;
    addKoin(-n.harga, 'Wadah ${n.nama} untuk ${f.nama}');
    f.wadah++;
    f.air = min(100.0, f.air + 30);
    f.mood = min(100.0, f.mood + 15);
    xp += 8;
    save();
    return '${f.nama} pindah ke ${n.nama}!';
  }

  /// Mengeluarkan ikan dari rak. Dicatat di kenangan.
  void buang(Ikan f) {
    kenangan.insert(0, Kenangan(f.nama, f.jenis, f.hari, 'diberikan ke penghobi lain', _now()));
    ikan.remove(f);
    save();
  }

  // ---------------- aksi rawat ----------------
  int hargaAdopsi(Jenis j) => gratis ? 0 : j.harga;

  Ikan adopsi(Jenis j, String namaIkan) {
    final h = hargaAdopsi(j);
    if (h > 0) addKoin(-h, 'Pelihara ${j.nama}');
    final f = Ikan(id: nid++, nama: namaIkan.trim().isEmpty ? 'Mochi' : namaIkan.trim(), jenis: j.id, kelamin: j.kelamin, slot: slotKosong ?? ikan.length);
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
      f.air = max(0.0, f.air - 8);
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
    f.air = max(0.0, f.air - 2);
    _cekHarian();
    mMakan++;
    _catatRawat();
    xp += 2;
    save();
    return msg;
  }

  String? gantiAir(Ikan f) {
    if ((inv['kondisioner'] ?? 0) <= 0) return null;
    String msg = 'Air wadah ${f.nama} lebih jernih';
    if (f.lastAir > 0 && (_now() - f.lastAir) / 1000 / detikPerJam < 6) {
      msg = 'Terlalu sering ganti air, ${f.nama} stres';
      f.mood = max(0.0, f.mood - 12);
    }
    inv['kondisioner'] = (inv['kondisioner'] ?? 0) - 1;
    f.air = min(100.0, f.air + 45);
    f.lastAir = _now();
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
    if (cocok && (f.sakit == 'siripbusuk' || f.sakit == 'whitespot') && f.air < 60) {
      msg = 'Obat kurang bekerja di air kotor. Ganti air dulu';
    } else if (cocok) {
      msg = '${f.nama} sembuh dari ${penyakitById(f.sakit!).nama.toLowerCase()}!';
      f.sakit = null;
      f.kesehatan = min(100.0, f.kesehatan + 18);
      xp += 15;
      _catatRawat();
    } else if (k == 'ketapang') {
      f.ketapangJam = 24;
      f.mood = min(100.0, f.mood + 8);
      if (f.sakit == 'stres') f.sakit = null;
      msg = 'Daun ketapang dimasukkan, air lebih awet';
    } else {
      msg = 'Obat tidak berpengaruh. Cek penyakitnya di Panduan';
    }
    save();
    return msg;
  }

  String cermin(Ikan f) {
    String msg;
    if (f.capek > 0 && (_now() - f.capek) / 1000 / detikPerJam < 4) {
      f.mood = max(0.0, f.mood - 4);
      msg = '${f.nama} capek, nanti lagi ya';
    } else {
      f.mood = min(100.0, f.mood + 15);
      f.capek = _now();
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

  void toggleFavorit(String id) {
    favorit.contains(id) ? favorit.remove(id) : favorit.add(id);
    save();
  }

  bool pakaiEnergi() {
    if (!masuk) return true; // tamu: main bebas, hasilnya tidak disimpan
    catchUp();
    if (energi <= 0) return false;
    if (energi == 5) energiT = _now();
    energi--;
    save();
    return true;
  }

  int selesaiMain(String gameId, bool menang, int skor) {
    final g = games.firstWhere((x) => x.id == gameId);
    var k = 0;
    if (gameId == 'buru') {
      k = (skor / 12).round();
    } else if (gameId == 'kontes') {
      k = (skor / 120).round();
    } else if (menang) {
      k = int.parse(g.hadiah.substring(1));
    }
    // Tamu: hitung hadiahnya saja, tidak disimpan.
    if (!masuk) return k;
    _cekHarian();
    mMain++;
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
