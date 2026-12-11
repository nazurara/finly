import 'package:flutter/material.dart';

import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login.dart';
import 'panduan.dart';
import 'toko.dart' show tokoKategori;
import 'wadah_art.dart';

/// Tampilan dekat satu wadah: ikan berenang, status, dan semua aksi rawat.
class WadahScreen extends StatefulWidget {
  final int id;
  const WadahScreen(this.id, {super.key});
  @override
  State<WadahScreen> createState() => _WadahScreenState();
}

class _WadahScreenState extends State<WadahScreen> {
  int _makan = 0, _kembang = 0, _segar = 0;

  Future<bool> _boleh() => perluMasuk(context, 'Merawat cupang butuh akun supaya progresmu aman.');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NightBg(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: app,
            builder: (context, _) {
              final f = app.ikanById(widget.id);
              if (f == null) {
                return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('Wadah ini sudah kosong.', style: body(15, color: C.mute)),
                    const SizedBox(height: 12),
                    LineButton('Kembali ke rak', onTap: () => Navigator.of(context).maybePop()),
                  ]),
                );
              }
              return LayoutBuilder(builder: (context, c) {
                final wide = c.maxWidth >= 900;
                final scene = _Scene(f: f, wide: wide, makan: _makan, kembang: _kembang, segar: _segar, onElus: () => _elus(f));
                final panel = _panel(f);
                return Bound(
                  max: wide ? kWideMax : kContentMax,
                  child: ListView(padding: const EdgeInsets.only(bottom: 28), children: [
                    ScreenHeader(f.nama, back: true),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
                      child: Text('${jenisById(f.jenis).nama} ${f.kelamin} · ${f.tahap} · hari ke-${f.hari}', style: body(13.5, color: C.mute)),
                    ),
                    const SizedBox(height: 12),
                    if (wide)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(flex: 6, child: scene),
                          const SizedBox(width: 20),
                          Expanded(flex: 5, child: panel),
                        ]),
                      )
                    else ...[
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: scene),
                      Padding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 0), child: panel),
                    ],
                  ]),
                );
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _panel(Ikan f) {
    final sakit = f.sakit != null;
    final next = f.wadah < wadahList.length - 1 ? wadahList[f.wadah + 1] : null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (sakit) FadeSlideIn(child: _BannerSakit(f)),
      if (sakit) const SizedBox(height: 12),
      FadeSlideIn(
        delay: 60,
        child: Row(children: [
          _Stat('heart', Tone.coral, 'Kesehatan', f.kesehatan, C.coral),
          const SizedBox(width: 10),
          _Stat('bowl', Tone.gold, 'Kenyang', f.kenyang, C.gold),
          const SizedBox(width: 10),
          _Stat('spark', Tone.leaf, 'Mood', f.mood, C.leaf),
        ]),
      ),
      const SizedBox(height: 10),
      FadeSlideIn(
        delay: 100,
        child: Panel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(children: [
            const IconBox('drop', tone: Tone.cream, size: 30, radius: 9, iconSize: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Column(children: [
                Row(children: [
                  Expanded(child: Text('Air bersih · ${f.w.nama} ${f.w.liter}', style: body(12.5, color: C.mute))),
                  Text('${f.air.round()}%', style: body(13, w: FontWeight.w800, color: f.air < 30 ? C.danger : C.white)),
                ]),
                const SizedBox(height: 6),
                Bar(f.air, f.air < 30 ? C.danger : C.sand, height: 6),
              ]),
            ),
          ]),
        ),
      ),
      if (sakit) _LangkahSakit(f),
      SectionTitle('Rawat sekarang', padding: const EdgeInsets.fromLTRB(0, 16, 0, 10), trailing: Text(_saran(f), style: body(12.5, w: FontWeight.w700, color: C.gold))),
      FadeSlideIn(
        delay: 140,
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 9,
          crossAxisSpacing: 9,
          childAspectRatio: 1.15,
          children: [
            _Act('bowl', Tone.gold, 'Beri makan', hot: f.kenyang < 40, onTap: () => _beriMakan(f)),
            _Act('drop', Tone.cream, 'Ganti air', hot: f.air < 50, onTap: () => _gantiAir(f)),
            _Act('pill', Tone.coral, 'Obati', hot: sakit, onTap: () => _obat(f)),
            _Act('mirror', Tone.leaf, 'Cermin', onTap: () async {
              if (!await _boleh() || !mounted) return;
              toast(context, app.cermin(f));
              setState(() => _kembang++);
            }),
            _Act('hand', Tone.cream, 'Elus kaca', onTap: () => _elus(f)),
            _Act('leaf', Tone.leaf, 'Dekor', onTap: _dekor),
          ],
        ),
      ),
      const SizedBox(height: 14),
      FadeSlideIn(
        delay: 180,
        child: Panel(
          padding: const EdgeInsets.all(14),
          child: next == null
              ? Row(children: [
                  const IconBox('trophy', tone: Tone.leaf),
                  const SizedBox(width: 12),
                  Expanded(child: Text('${f.nama} sudah tinggal di wadah terbaik.', style: body(14, w: FontWeight.w700, color: C.white))),
                ])
              : Row(children: [
                  SizedBox(width: 70, height: 62, child: FittedBox(child: WadahArt(level: f.wadah + 1, width: 120, hidup: false))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Upgrade ke ${next.nama}', style: body(14.5, w: FontWeight.w800, color: C.white)),
                      Text('${next.liter} · ${next.ket}', style: body(12.5, color: C.mute, height: 1.35)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Pressable(
                    onTap: () => _upgrade(f),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(gradient: goldGradient, borderRadius: BorderRadius.circular(12)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Ico('coin', size: 14, color: C.ink, stroke: 2.4),
                        const SizedBox(width: 4),
                        Text(fmt(next.harga), style: body(13.5, w: FontWeight.w800, color: C.ink)),
                      ]),
                    ),
                  ),
                ]),
        ),
      ),
      const SizedBox(height: 14),
      FadeSlideIn(
        delay: 220,
        child: Pressable(
          scale: .98,
          onTap: () => _buang(f),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: alpha(C.danger, .45)), color: alpha(C.danger, .08)),
            child: Row(children: [
              const Ico('trash', size: 18, color: C.coral),
              const SizedBox(width: 10),
              Expanded(child: Text('Buang ikan dari rak', style: body(14, w: FontWeight.w700, color: C.coral))),
              const Ico('chevR', size: 16, color: C.coral),
            ]),
          ),
        ),
      ),
    ]);
  }

  String _saran(Ikan f) {
    if (f.sakit != null) return 'Segera obati';
    if (f.kenyang < 40) return '${f.nama} mulai lapar';
    if (f.air < 50) return 'Air mulai keruh';
    if (f.mood < 40) return '${f.nama} bosan';
    return 'Semua terkendali';
  }

  Future<void> _elus(Ikan f) async {
    if (!await _boleh() || !mounted) return;
    toast(context, app.elus(f));
    setState(() => _kembang++);
  }

  Future<void> _beriMakan(Ikan f) async {
    if (!await _boleh() || !mounted) return;
    if (app.pakanTersedia.isEmpty) {
      final ok = await confirmDialog(context, title: 'Pakan habis', message: 'Beli pakan di Toko pakai koin dari Main.', ok: 'Ke Toko');
      if (ok == true && mounted) {
        tokoKategori.value = 'Pakan';
        goTab(context, 3);
      }
      return;
    }
    if (!mounted) return;
    showSheet(context, (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sheetTitle('Beri makan ${f.nama}', 'Kenyang ${f.kenyang.round()}%. Jangan beri makan saat masih kenyang, nanti kembung dan air cepat kotor.'),
          RowGroup([
            for (final it in itemList.where((i) => i.pakan))
              ListRow(
                icon: 'bowl',
                title: it.nama,
                sub: 'Sisa ${app.inv[it.id] ?? 0} · +${it.kenyang.round()} kenyang${it.kesehatan > 0 ? ', +${it.kesehatan.round()} sehat' : ''}${it.mood > 0 ? ', +${it.mood.round()} mood' : ''}',
                dim: (app.inv[it.id] ?? 0) <= 0,
                onTap: (app.inv[it.id] ?? 0) <= 0
                    ? null
                    : () {
                        Navigator.pop(c);
                        toast(context, app.beriMakan(f, it.id));
                        setState(() => _makan++);
                      },
              ),
          ]),
        ]));
  }

  Future<void> _gantiAir(Ikan f) async {
    if (!await _boleh() || !mounted) return;
    final m = app.gantiAir(f);
    if (m == null) {
      final ok = await confirmDialog(context, title: 'Kondisioner habis', message: 'Air keran harus disiapkan dulu dengan kondisioner supaya aman untuk cupang.', ok: 'Ke Toko');
      if (ok == true && mounted) {
        tokoKategori.value = 'Perawatan';
        goTab(context, 3);
      }
      return;
    }
    toast(context, m);
    setState(() => _segar++);
  }

  Future<void> _obat(Ikan f) async {
    if (!await _boleh() || !mounted) return;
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
            sheetTitle('Atur dekor', 'Dekor menaikkan mood semua cupangmu.'),
            RowGroup([
              for (final it in itemList.where((i) => i.dekor))
                ListRow(
                  icon: 'leaf',
                  tone: Tone.leaf,
                  title: it.nama,
                  sub: it.ket,
                  trailing: app.dekor.contains(it.id) ? Text('Terpasang', style: body(12.5, w: FontWeight.w800, color: C.leaf)) : Tag('${it.harga} koin'),
                  onTap: app.dekor.contains(it.id)
                      ? null
                      : () async {
                          if (!await _boleh()) return;
                          if (!mounted) return;
                          toast(context, app.beli(it) ?? 'Koin belum cukup');
                        },
                ),
            ]),
          ]),
        ));
  }

  Future<void> _upgrade(Ikan f) async {
    if (!await _boleh() || !mounted) return;
    final n = wadahList[f.wadah + 1];
    if (app.koin < n.harga) {
      toast(context, 'Koin belum cukup untuk ${n.nama} (${fmt(n.harga)} koin)');
      return;
    }
    final ok = await confirmDialog(context, title: 'Pindahkan ke ${n.nama}?', message: '${n.liter}, ${n.ket.toLowerCase()}. Harga ${fmt(n.harga)} koin.', ok: 'Upgrade');
    if (ok == true && mounted) {
      toast(context, app.upgradeWadah(f) ?? 'Koin belum cukup');
      setState(() => _segar++);
    }
  }

  Future<void> _buang(Ikan f) async {
    if (!await _boleh() || !mounted) return;
    final ok = await confirmDialog(
      context,
      title: 'Buang ${f.nama}?',
      message: '${f.nama} akan dikeluarkan dari rak dan tidak bisa kembali. Di dunia nyata, jangan lepas cupang ke sungai atau selokan: berikan ke teman atau komunitas penghobi.',
      ok: 'Ya, keluarkan',
      danger: true,
    );
    if (ok == true && mounted) {
      final nama = f.nama;
      app.buang(f);
      Navigator.of(context).maybePop();
      final ctx = navKey.currentContext;
      if (ctx != null) toast(ctx, '$nama sudah diberikan ke penghobi lain');
    }
  }
}

/// Wadah besar di atas meja, dengan lampu hangat. Ketuk kacanya untuk memanggil ikan.
class _Scene extends StatelessWidget {
  final Ikan f;
  final bool wide;
  final int makan, kembang, segar;
  final VoidCallback onElus;
  const _Scene({required this.f, required this.wide, required this.makan, required this.kembang, required this.segar, required this.onElus});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final jar = f.wadah < 2;
      final w = (jar ? c.maxWidth * .56 : c.maxWidth * .9).clamp(140.0, jar ? 300.0 : 560.0).toDouble();
      final h = w * rasioWadah(f.wadah);
      return Container(
        height: h + 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: alpha(C.gold, .22)),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF4E1216), Color(0xFF2E080A)]),
          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 16))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(alignment: Alignment.bottomCenter, children: [
          Positioned(
            top: -40,
            child: Container(
              width: w * 1.6,
              height: w * 1.2,
              decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0x59FFC878), Color(0x00FFC878)])),
            ),
          ),
          const Positioned(left: 0, right: 0, top: 6, child: BulbString()),
          const Positioned(left: 16, right: 16, bottom: 22, child: MejaPapan(height: 30)),
          Positioned(
            bottom: 48,
            child: Semantics(
              button: true,
              label: 'Ketuk kaca untuk memanggil ${f.nama}',
              child: GestureDetector(
                onTap: onElus,
                child: Hero(
                  tag: 'wadah-${f.id}',
                  flightShuttleBuilder: heroWadah,
                  child: WadahArt(
                    level: f.wadah,
                    jenis: jenisById(f.jenis),
                    width: w,
                    sakit: f.sakit != null,
                    air: f.air,
                    makanTick: makan,
                    kembangTick: kembang,
                    segarTick: segar,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 14,
            top: 40,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: f.sakit != null ? const Color(0xEBC0392B) : const Color(0xEBFFE2B8), borderRadius: BorderRadius.circular(999)),
              child: Text(
                f.sakit != null ? '${f.nama} lemas di dasar' : f.kenyang < 40 ? '${f.nama} menunggu makan' : '${f.nama} berenang santai',
                style: body(12.5, w: FontWeight.w800, color: f.sakit != null ? C.white : C.ink),
              ),
            ),
          ),
        ]),
      );
    });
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
          TweenAnimationBuilder<double>(
            tween: Tween(end: v),
            duration: const Duration(milliseconds: 600),
            builder: (_, x, __) => Text('${x.round()}%', style: body(19, w: FontWeight.w800, color: low ? C.danger : C.white)),
          ),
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
  final bool hot;
  final VoidCallback onTap;
  const _Act(this.icon, this.tone, this.label, {required this.onTap, this.hot = false});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Pressable(
          onTap: onTap,
          child: Panel(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
            fill: hot ? alpha(C.gold, .12) : null,
            border: hot ? alpha(C.gold, .75) : null,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconBox(icon, tone: tone, size: 40, radius: 20),
              const SizedBox(height: 6),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12.5, w: FontWeight.w700, color: C.white)),
            ]),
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
    final airOk = f.air >= 60;
    final hangat = app.alat.contains('pemanas') || f.wadah >= 4;
    final steps = <(bool, String, String)>[];
    if (f.sakit == 'siripbusuk' || f.sakit == 'whitespot') steps.add((airOk, 'Ganti sebagian air', airOk ? 'Air sudah cukup bersih' : 'Air bersih ${f.air.round()}% · pakai 1 kondisioner'));
    if (p.obat != null) steps.add((false, 'Beri ${itemById(p.obat!).nama.toLowerCase()}', 'Punya ${app.inv[p.obat!] ?? 0} · tombol Obati'));
    if (f.sakit == 'whitespot') steps.add((hangat, 'Pasang pemanas', hangat ? 'Air sudah hangat' : 'Jaga suhu 25–28 °C'));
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
