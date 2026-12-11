import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'akun.dart' show showKoleksi;
import 'lapak.dart';
import 'panduan.dart';
import 'toko.dart' show tokoKategori;

class AkuariumScreen extends StatefulWidget {
  const AkuariumScreen({super.key});
  @override
  State<AkuariumScreen> createState() => _AkuariumScreenState();
}

class _AkuariumScreenState extends State<AkuariumScreen> {
  int? _sel;
  final _tankKey = GlobalKey<_TankViewState>();

  Ikan? get _ikan {
    if (app.ikan.isEmpty) return null;
    return app.ikanById(_sel ?? -1) ?? app.ikan.first;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final f = _ikan;
        if (f == null) return const _Kosong();
        final j = jenisById(f.jenis);
        final sakit = f.sakit != null;
        return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          const ScreenHeader('Akuariumku'),
          if (sakit)
            Padding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 12), child: _BannerSakit(f))
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Hari ke-${f.hari} bersama', style: body(13.5, w: FontWeight.w700, color: C.gold)),
                    Text(f.nama, style: display(34)),
                    Text('${j.nama} ${f.kelamin} · ${f.tahap}', style: body(13, color: C.mute)),
                  ]),
                ),
                Pressable(
                  onTap: () {
                    tokoKategori.value = 'Akuarium';
                    goTab(context, 3);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(color: const Color(0x4D000000), borderRadius: BorderRadius.circular(999), border: Border.all(color: alpha(C.gold, .3))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Ico('tank', size: 14, color: C.cream, stroke: 2),
                      const SizedBox(width: 6),
                      Text('${app.tankNow.liter} · Upgrade', style: body(12.5, w: FontWeight.w700, color: C.cream)),
                    ]),
                  ),
                ),
              ]),
            ),
          TankView(key: _tankKey, ikan: f, height: sakit ? 200 : 228),
          if (app.ikan.length > 1)
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                itemCount: app.ikan.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final x = app.ikan[i];
                  return Pill('${x.nama}${x.sakit != null ? ' · sakit' : ''}', on: x.id == f.id, onTap: () => setState(() => _sel = x.id));
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: Row(children: [
              _Stat('heart', Tone.coral, 'Kesehatan', f.kesehatan, C.coral),
              const SizedBox(width: 10),
              _Stat('bowl', Tone.gold, 'Kenyang', f.kenyang, C.gold),
              const SizedBox(width: 10),
              _Stat('spark', Tone.leaf, 'Mood', f.mood, C.leaf),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
            child: Panel(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                const IconBox('drop', tone: Tone.cream, size: 30, radius: 9, iconSize: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(children: [
                    Row(children: [
                      Expanded(child: Text('Air bersih', style: body(12.5, color: C.mute))),
                      Text('${app.air.round()}%', style: body(13, w: FontWeight.w800, color: app.air < 30 ? C.danger : C.white)),
                    ]),
                    const SizedBox(height: 6),
                    Bar(app.air, app.air < 30 ? C.danger : C.sand, height: 6),
                  ]),
                ),
              ]),
            ),
          ),
          if (sakit) Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 0), child: _LangkahSakit(f)),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
            child: SectionTitle('Rawat sekarang',
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 10),
                trailing: Text(_saran(f), style: body(12.5, w: FontWeight.w700, color: C.gold))),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: GridView.count(
              crossAxisCount: MediaQuery.sizeOf(context).width >= 600 ? 8 : 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 9,
              crossAxisSpacing: 9,
              childAspectRatio: .9,
              children: [
                _Act('bowl', Tone.gold, 'Makan', hot: f.kenyang < 40, onTap: () => _makan(f)),
                _Act('drop', Tone.cream, 'Ganti air', hot: app.air < 50, onTap: _gantiAir),
                _Act('pill', Tone.coral, 'Obati', hot: sakit, onTap: () => _obat(f)),
                _Act('mirror', Tone.leaf, 'Cermin', onTap: () {
                  toast(context, app.cermin(f));
                  _tankKey.currentState?.flare();
                }),
                _Act('hand', Tone.cream, 'Elus kaca', onTap: () {
                  toast(context, app.elus(f));
                  _tankKey.currentState?.lure();
                }),
                _Act('leaf', Tone.leaf, 'Dekor', onTap: () => _dekor()),
                _Act('frame', Tone.gold, 'Kenangan', onTap: () => showKoleksi(context)),
                _Act('heart', Tone.coral, 'Kawinkan', locked: true, onTap: () => toast(context, 'Kawinkan segera hadir di versi berikutnya')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: Pressable(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LapakScreen())),
              child: Panel(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Ico('plus', size: 16, color: C.gold, stroke: 2.2),
                  const SizedBox(width: 6),
                  Text('Tambah cupang (${app.ikan.length}/${app.tankNow.muat})', style: body(13.5, w: FontWeight.w700, color: C.gold)),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(app.demo ? 'Mode demo: 1 menit = 1 jam di simulasi · ubah di Akun' : 'Waktu nyata · ubah di Akun', textAlign: TextAlign.center, style: body(12, color: C.mute)),
          ),
        ]);
      },
    );
  }

  String _saran(Ikan f) {
    if (f.sakit != null) return 'Segera obati';
    if (f.kenyang < 40) return '${f.nama} mulai lapar';
    if (app.air < 50) return 'Air mulai keruh';
    if (f.mood < 40) return '${f.nama} bosan';
    return 'Semua terkendali';
  }

  void _makan(Ikan f) {
    final ada = app.pakanTersedia;
    if (ada.isEmpty) {
      confirmDialog(context, title: 'Pakan habis', message: 'Beli pakan di Toko pakai koin dari Main.', ok: 'Ke Toko').then((ok) {
        if (ok == true && mounted) {
          tokoKategori.value = 'Pakan';
          goTab(context, 3);
        }
      });
      return;
    }
    showSheet(context, (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sheetTitle('Beri makan ${f.nama}', 'Kenyang ${f.kenyang.round()}%. Jangan beri makan saat masih kenyang, nanti kembung dan air cepat kotor.'),
          RowGroup([
            for (final it in itemList.where((i) => i.pakan))
              ListRow(
                icon: 'bowl',
                tone: Tone.gold,
                title: it.nama,
                sub: 'Sisa ${app.inv[it.id] ?? 0} · +${it.kenyang.round()} kenyang${it.kesehatan > 0 ? ', +${it.kesehatan.round()} sehat' : ''}${it.mood > 0 ? ', +${it.mood.round()} mood' : ''}',
                dim: (app.inv[it.id] ?? 0) <= 0,
                onTap: (app.inv[it.id] ?? 0) <= 0
                    ? null
                    : () {
                        Navigator.pop(c);
                        toast(context, app.beriMakan(f, it.id));
                        _tankKey.currentState?.feed();
                      },
              ),
          ]),
        ]));
  }

  void _gantiAir() {
    final m = app.gantiAir();
    if (m == null) {
      confirmDialog(context, title: 'Kondisioner habis', message: 'Air keran harus disiapkan dulu dengan kondisioner supaya aman untuk cupang.', ok: 'Ke Toko').then((ok) {
        if (ok == true && mounted) {
          tokoKategori.value = 'Perawatan';
          goTab(context, 3);
        }
      });
      return;
    }
    toast(context, m);
    _tankKey.currentState?.fresh();
  }

  void _obat(Ikan f) {
    final p = f.sakit != null ? penyakitById(f.sakit!) : null;
    final ket = p == null
        ? 'Cupang ini sehat. Daun ketapang bisa dipakai untuk menjaga air.'
        : f.sakit == 'kembung'
            ? 'Kembung tidak butuh obat: puasakan sekitar 1 hari.'
            : f.sakit == 'lemas'
                ? 'Lemas tidak butuh obat: beri makan sekarang.'
                : 'Pilih obat yang sesuai. Obat yang salah tidak berpengaruh.';
    showSheet(context, (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sheetTitle('Beri obat ${f.nama}', '${p?.nama ?? 'Sehat'}. $ket'),
          RowGroup([
            for (final k in ['obat_sirip', 'obat_ws', 'obat_luka', 'ketapang'])
              ListRow(
                icon: k == 'ketapang' ? 'leaf' : 'pill',
                tone: k == 'ketapang' ? Tone.leaf : Tone.coral,
                title: itemById(k).nama,
                sub: 'Punya ${app.inv[k] ?? 0} · ${itemById(k).ket}',
                dim: (app.inv[k] ?? 0) <= 0,
                onTap: (app.inv[k] ?? 0) <= 0
                    ? null
                    : () {
                        Navigator.pop(c);
                        toast(context, app.beriObat(f, k));
                      },
              ),
          ]),
          const SizedBox(height: 12),
          LineButton('Beli obat di Toko', onTap: () {
            Navigator.pop(c);
            tokoKategori.value = 'Perawatan';
            goTab(context, 3);
          }),
        ]));
  }

  void _dekor() {
    showSheet(context, (c) => ListenableBuilder(
          listenable: app,
          builder: (c, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            sheetTitle('Atur dekor', 'Dekor menaikkan mood semua cupang.'),
            RowGroup([
              for (final it in itemList.where((i) => i.dekor))
                ListRow(
                  icon: 'leaf',
                  tone: Tone.leaf,
                  title: it.nama,
                  sub: it.ket,
                  trailing: app.dekor.contains(it.id)
                      ? Text('Terpasang', style: body(12.5, w: FontWeight.w800, color: C.leaf))
                      : Tag('${it.harga} koin'),
                  onTap: app.dekor.contains(it.id)
                      ? null
                      : () {
                          final m = app.beli(it);
                          toast(context, m ?? 'Koin belum cukup');
                        },
                ),
            ]),
          ]),
        ));
  }
}

class _Stat extends StatelessWidget {
  final String icon, label;
  final Tone tone;
  final double v;
  final Color c;
  const _Stat(this.icon, this.tone, this.label, this.v, this.c);
  @override
  Widget build(BuildContext context) {
    final low = v < 30;
    return Expanded(
      child: Panel(
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Ico(icon, size: 15, color: toneColors(tone).$2, stroke: 2.2), const SizedBox(width: 5), Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: body(12, color: C.mute)))]),
          const SizedBox(height: 3),
          Text('${v.round()}%', style: body(19, w: FontWeight.w800, color: low ? C.danger : C.white)),
          const SizedBox(height: 6),
          Bar(v, low ? C.danger : c, height: 6),
        ]),
      ),
    );
  }
}

class _Act extends StatelessWidget {
  final String icon, label;
  final Tone tone;
  final bool hot, locked;
  final VoidCallback onTap;
  const _Act(this.icon, this.tone, this.label, {required this.onTap, this.hot = false, this.locked = false});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Pressable(
          onTap: onTap,
          child: Opacity(
            opacity: locked ? .7 : 1,
            child: Panel(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
              fill: hot ? alpha(C.gold, .12) : null,
              border: hot ? alpha(C.gold, .75) : null,
              child: Stack(clipBehavior: Clip.none, children: [
                Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    IconBox(icon, tone: tone, size: 38, radius: 19),
                    const SizedBox(height: 6),
                    Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12.5, w: FontWeight.w700, color: C.white)),
                  ]),
                ),
                if (locked) const Positioned(right: 4, top: -2, child: Ico('lock', size: 12, color: C.gold, stroke: 2.4)),
              ]),
            ),
          ),
        ),
      );
}

class _BannerSakit extends StatelessWidget {
  final Ikan f;
  const _BannerSakit(this.f);
  @override
  Widget build(BuildContext context) {
    final p = penyakitById(f.sakit!);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [C.red, Color(0xFF7A1414)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x66FFB496)),
        boxShadow: const [BoxShadow(color: Color(0x73780A0A), blurRadius: 28, offset: Offset(0, 12))],
      ),
      child: Row(children: [
        Container(width: 46, height: 46, decoration: BoxDecoration(color: const Color(0x29FFF0DC), borderRadius: BorderRadius.circular(14)), alignment: Alignment.center, child: const Ico('warn', size: 24, color: C.white, stroke: 2)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${f.nama} kena ${p.nama.toLowerCase()}', style: display(21, shadow: false)),
            const SizedBox(height: 3),
            Text(p.gejala, style: body(13, color: const Color(0xFFFFE2CC))),
          ]),
        ),
      ]),
    );
  }
}

class _LangkahSakit extends StatelessWidget {
  final Ikan f;
  const _LangkahSakit(this.f);
  @override
  Widget build(BuildContext context) {
    final p = penyakitById(f.sakit!);
    final airOk = app.air >= 60;
    final steps = <(bool, String, String)>[];
    if (f.sakit == 'siripbusuk' || f.sakit == 'whitespot') steps.add((airOk, 'Ganti sebagian air', airOk ? 'Air sudah cukup bersih' : 'Air bersih ${app.air.round()}% · pakai 1 kondisioner'));
    if (f.sakit == 'luka') steps.add((app.alat.contains('sekat'), 'Pisahkan dengan sekat', app.alat.contains('sekat') ? 'Sekat sudah terpasang' : 'Beli sekat di Toko'));
    if (p.obat != null) steps.add((false, 'Beri ${itemById(p.obat!).nama.toLowerCase()}', 'Punya ${app.inv[p.obat!] ?? 0} · tombol Obati'));
    if (f.sakit == 'whitespot') steps.add((app.alat.contains('pemanas'), 'Pasang pemanas', 'Jaga suhu 25–28 °C'));
    if (f.sakit == 'kembung') steps.add((false, 'Puasakan sekitar 1 hari', 'Sisa puasa ${f.puasa} jam simulasi'));
    if (f.sakit == 'lemas') steps.add((false, 'Beri makan sekarang', 'Pelet, cacing, jentik, atau artemia'));
    final firstOpen = steps.indexWhere((s) => !s.$1);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle('Langkah perawatan',
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 10),
          trailing: LinkText('Baca panduan', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PanduanScreen(bukaPenyakit: f.sakit))))),
      RowGroup([
        for (var k = 0; k < steps.length; k++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Opacity(
              opacity: steps[k].$1 ? .65 : 1,
              child: Row(children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: steps[k].$1 ? C.leaf : k == firstOpen ? C.gold : null,
                    border: steps[k].$1 || k == firstOpen ? null : Border.all(color: alpha(C.gold, .5), width: 2),
                  ),
                  alignment: Alignment.center,
                  child: steps[k].$1
                      ? const Ico('check', size: 15, color: Color(0xFF1E3A0E), stroke: 3)
                      : Text('${k + 1}', style: body(13, w: FontWeight.w800, color: k == firstOpen ? C.ink : C.gold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(steps[k].$2, style: body(14, w: FontWeight.w700, color: C.white).copyWith(decoration: steps[k].$1 ? TextDecoration.lineThrough : null)),
                    Text(steps[k].$3, style: body(12.5, color: C.mute)),
                  ]),
                ),
              ]),
            ),
          ),
      ]),
      const SizedBox(height: 8),
      Text('Kalau dibiarkan, kesehatan ${f.nama} terus turun dan ia bisa mati.', style: body(12.5, color: C.mute)),
    ]);
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong();
  @override
  Widget build(BuildContext context) {
    Widget chk(String t, String d) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 24, height: 24, margin: const EdgeInsets.only(top: 1), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.gold, width: 2))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t, style: body(14, w: FontWeight.w700, color: C.white)),
                Text(d, style: body(12.5, color: C.mute, height: 1.4)),
              ]),
            ),
          ]),
        );
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      const ScreenHeader('Akuariumku'),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Belum ada penghuni', style: body(13.5, w: FontWeight.w700, color: C.gold)),
          Text('Akuariummu\nmasih sepi', style: display(30)),
        ]),
      ),
      Stack(children: [
        const TankView(ikan: null, height: 200),
        Positioned.fill(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: const Color(0x8C1E0406), borderRadius: BorderRadius.circular(999)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Ico('fish', size: 17, color: C.white, stroke: 2),
                const SizedBox(width: 8),
                Text('Air sudah siap, tinggal cupangnya', style: body(13.5, w: FontWeight.w700, color: C.white)),
              ]),
            ),
          ),
        ),
      ]),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          GoldButton(app.gratis ? 'Pilih cupang pertama, gratis' : 'Pilih cupang', icon: 'heart', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LapakScreen()))),
          const SectionTitle('Sebelum cupang datang', padding: EdgeInsets.fromLTRB(0, 18, 0, 10)),
          RowGroup([
            chk('Endapkan air semalam', 'Atau pakai kondisioner supaya klorin hilang.'),
            chk('Pasang tutup akuarium', 'Cupang bisa melompat keluar dari air.'),
            chk('Siapkan pelet secukupnya', 'Kamu punya ${app.inv['pelet'] ?? 0} porsi pelet di inventaris.'),
          ]),
          if (app.kenangan.isNotEmpty) ...[
            const SizedBox(height: 12),
            LineButton('Kenangan (${app.kenangan.length})', icon: 'frame', onTap: () => showKoleksi(context)),
          ],
        ]),
      ),
    ]);
  }
}

// ---------------------------------------------------------------- akuarium hidup

class TankView extends StatefulWidget {
  final Ikan? ikan;
  final double height;
  const TankView({super.key, required this.ikan, this.height = 228});
  @override
  State<TankView> createState() => _TankViewState();
}

class _Pel {
  double x, y, vy;
  bool eaten = false;
  _Pel(this.x, this.y, this.vy);
}

class _TankViewState extends State<TankView> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _r = Random();
  Duration _last = Duration.zero;
  double _x = 70, _y = 70, _tx = 120, _ty = 90, _idle = 0, _t = 0;
  bool _right = true;
  double _flare = 0, _fresh = 0;
  Offset? _lure;
  double _lureT = 0;
  final List<_Pel> _pels = [];
  final List<(double, double, double)> _bubs = List.generate(7, (i) => (Random(i).nextDouble(), Random(i + 9).nextDouble(), 4 + (i % 3) * 2.0));
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void feed() {
    if (_size == Size.zero) return;
    for (var i = 0; i < 5; i++) {
      _pels.add(_Pel(_size.width * (.25 + _r.nextDouble() * .5), 14 + _r.nextDouble() * 4, 12 + _r.nextDouble() * 10));
    }
  }

  void flare() => _flare = 1.8;
  void fresh() => _fresh = 1.6;
  void lure() {
    _lure = Offset(_size.width / 2, 40);
    _lureT = 2.2;
  }

  void _tick(Duration d) {
    final dt = ((d - _last).inMicroseconds / 1e6).clamp(0, .05).toDouble();
    _last = d;
    if (!mounted || _size == Size.zero) return;
    _t += dt;
    _flare = max(0, _flare - dt);
    _fresh = max(0, _fresh - dt);
    _lureT = max(0, _lureT - dt);
    if (_lureT == 0) _lure = null;
    final f = widget.ikan;
    final lemas = f != null && (f.sakit == 'lemas' || f.kesehatan < 30 || f.sakit != null);
    const fw = 104.0;
    // target: pelet terdekat > umpan > berkeliling
    _Pel? target;
    for (final p in _pels) {
      if (!p.eaten && (target == null || p.y < target.y)) target = p;
    }
    if (target != null) {
      _tx = target.x - fw / 2;
      _ty = target.y - 20;
    } else if (_lure != null) {
      _tx = _lure!.dx - fw / 2;
      _ty = _lure!.dy;
    } else {
      _idle -= dt;
      final dx = _tx - _x, dy = _ty - _y;
      if (sqrt(dx * dx + dy * dy) < 6 && _idle <= 0) {
        final low = _size.height - 80;
        _tx = 10 + _r.nextDouble() * max(1, _size.width - fw - 20);
        _ty = lemas ? low - _r.nextDouble() * 16 : 24 + _r.nextDouble() * max(1, low - 40);
        _idle = .4 + _r.nextDouble() * 1.6;
      }
    }
    final speed = lemas ? 22.0 : target != null ? 90.0 : 46.0;
    final dx = _tx - _x, dy = _ty - _y, dist = sqrt(dx * dx + dy * dy);
    if (dist > 1) {
      _x += dx / dist * min(dist, speed * dt);
      _y += dy / dist * min(dist, speed * .7 * dt);
      if (dx.abs() > 2) _right = dx > 0;
    }
    for (final p in _pels) {
      if (p.eaten) continue;
      p.y += p.vy * dt;
      p.vy = max(4, p.vy - 2 * dt);
      final mouth = Offset(_x + (_right ? fw * .9 : fw * .1), _y + 30);
      if ((Offset(p.x, p.y) - mouth).distance < 18) p.eaten = true;
      if (p.y > _size.height - 30) p.eaten = true;
    }
    _pels.removeWhere((p) => p.eaten);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.ikan;
    final sick = f?.sakit != null;
    final j = f != null ? jenisById(f.jenis) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: alpha(C.gold, .45), width: 1.5),
          boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 34, offset: Offset(0, 16))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: LayoutBuilder(builder: (_, c) {
            _size = Size(c.maxWidth, c.maxHeight);
            final bob = sin(_t * 2.2) * 3;
            return Stack(children: [
              Positioned.fill(child: Image.asset('assets/img/tankbg.jpg', fit: BoxFit.cover)),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const RadialGradient(center: Alignment(-.2, -1.2), radius: 1.2, colors: [Color(0x4DFFD696), Color(0x00FFD696)]),
                    color: sick ? const Color(0x59463C28) : null,
                  ),
                ),
              ),
              for (final (lx, w, a) in [(60.0, 90.0, .26), (200.0, 60.0, .18)])
                Positioned(
                  left: lx,
                  top: 0,
                  bottom: 0,
                  width: w,
                  child: Transform(
                    transform: Matrix4.skewX(-.21),
                    child: Opacity(
                      opacity: .7 + .3 * sin(_t * .9 + lx),
                      child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.fromRGBO(255, 236, 180, a), const Color(0x00FFECB4)], stops: const [0, .8]))),
                    ),
                  ),
                ),
              Positioned(left: 0, right: 0, top: 0, height: 14, child: Container(color: const Color(0x2EFFFAEB))),
              Positioned(left: 0, right: 0, top: 14, height: 2, child: Container(color: const Color(0x99FFFAEB))),
              Positioned(left: c.maxWidth - 110, top: 8, child: Transform.rotate(angle: -.25, child: const ProdArt('ketapang', size: 32))),
              for (final p in _pels)
                Positioned(
                  left: p.x - 3,
                  top: p.y - 3,
                  child: Container(width: 7, height: 7, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFC8792E), boxShadow: [BoxShadow(color: Color(0xFF7A3E12), offset: Offset(-1, -1))])),
                ),
              if (j != null)
                Positioned(
                  left: _x,
                  top: _y + bob,
                  child: Transform.rotate(
                    angle: sick ? (_right ? .24 : -.24) : sin(_t * 1.6) * .04,
                    child: Transform.scale(
                      scale: _flare > 0 ? 1 + .12 * sin(_flare / 1.8 * pi) : 1,
                      child: FishImg(
                        j,
                        width: 104,
                        faceLeft: !_right,
                        filter: sick ? const ColorFilter.matrix([.6, .3, .1, 0, 0, .2, .65, .1, 0, 0, .2, .3, .45, 0, 0, 0, 0, 0, 1, 0]) : null,
                      ),
                    ),
                  ),
                ),
              if (f?.sakit == 'whitespot' && j != null)
                for (final (ox, oy) in [(.3, .4), (.44, .52), (.58, .38), (.36, .6), (.62, .56), (.5, .44)])
                  Positioned(left: _x + 104 * ox, top: _y + bob + 80 * oy, child: Container(width: 3.5, height: 3.5, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white))),
              for (final (bx, ph, s) in _bubs)
                Builder(builder: (_) {
                  final p = ((_t / (3 + s * .3)) + ph) % 1.0;
                  final extra = _fresh > 0 ? 1.0 : 0.0;
                  return Positioned(
                    left: 40 + bx * (c.maxWidth - 80) + sin(p * 6) * 4,
                    top: c.maxHeight * (1 - p) - 10,
                    child: Opacity(
                      opacity: (p < .15 ? p / .15 : 1 - p).clamp(0, 1).toDouble(),
                      child: Container(width: s + extra * 4, height: s + extra * 4, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xB3FFF0D2)))),
                    ),
                  );
                }),
              if (_fresh > 0) Positioned.fill(child: IgnorePointer(child: Container(color: Color.fromRGBO(255, 250, 235, .18 * _fresh / 1.6)))),
              const Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment(-.5, -.3), colors: [Color(0x14FFFFFF), Color(0x00FFFFFF)]))))),
              if (f != null)
                Positioned(
                  left: 12,
                  top: 22,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(color: sick ? const Color(0xEBC0392B) : const Color(0xEBFFE2B8), borderRadius: BorderRadius.circular(999)),
                    child: Text(_status(f), style: body(12, w: FontWeight.w800, color: sick ? C.white : C.ink)),
                  ),
                ),
            ]);
          }),
        ),
      ),
    );
  }

  String _status(Ikan f) {
    if (f.sakit != null) return '${f.nama} lemas di dasar';
    if (_pels.isNotEmpty) return '${f.nama} naik makan';
    if (_flare > 0) return '${f.nama} mengembangkan sirip';
    if (f.kenyang < 40) return '${f.nama} lapar';
    if (f.mood > 70) return '${f.nama} ceria';
    return '${f.nama} berenang santai';
  }
}
