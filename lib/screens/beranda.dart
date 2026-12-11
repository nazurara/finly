import 'package:flutter/material.dart';

import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'detail.dart';
import 'lapak.dart';
import 'login.dart';
import 'panduan.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  String _salam() {
    final j = DateTime.now().hour;
    return j < 11 ? 'Selamat pagi' : j < 15 ? 'Selamat siang' : j < 18 ? 'Selamat sore' : 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth >= 900;
        final f = app.ikan.isNotEmpty ? ([...app.ikan]..sort((a, b) => warnaSkor(a).compareTo(warnaSkor(b)))).first : null;
        final day = DateTime.now().difference(DateTime(2026)).inDays;
        final show = [
          ['koi', 'Kalem'],
          ['crowntail', 'Galak'],
          ['hmmagenta', 'Anggun']
        ];
        final salam = FadeSlideIn(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${_salam()}, ${app.namaTampil}', style: body(14.5, w: FontWeight.w700, color: C.gold)),
            const SizedBox(height: 6),
            Text(f == null ? 'Pilih teman,\nrawat bersama.' : '${f.nama}\nmenunggumu.', style: display(wide ? 56 : 42, shadow: false).copyWith(height: .98)),
          ]),
        );
        final bags = SizedBox(
          height: 300,
          child: Stack(clipBehavior: Clip.none, children: [
            const Positioned(left: -10, right: -10, top: -8, child: Bamboo()),
            Positioned(
              left: 14,
              right: 14,
              top: 0,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 560 : 460),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (var k = 0; k < 3; k++)
                      HangingBag(
                        jenisById(show[k][0]),
                        tag: show[k][1],
                        label: jenisById(show[k][0]).nama,
                        rope: [24.0, 46.0, 16.0][k],
                        delay: k * .35,
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(jenisById(show[k][0])))),
                      ),
                  ]),
                ),
              ),
            ),
          ]),
        );
        final kartu = FadeSlideIn(delay: 120, child: f == null ? _AjakanGratis(gratis: app.gratis) : _KartuRawat(f));
        final papan = FadeSlideIn(delay: 200, child: _PapanTips(tip: tips[day % tips.length]));
        final header = Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Row(children: [
            if (!wide) Image.asset('assets/img/logo.webp', height: 64),
            const Spacer(),
            const CoinChip(),
            const SizedBox(width: 8),
            RoundIconButton('user', 'Profil', () => goTab(context, 4)),
          ]),
        );
        if (wide) {
          return Stack(children: [
            const Positioned(left: 0, right: 0, top: 70, child: BulbString()),
            const Positioned(right: 380, top: 40, child: Lantern(size: 18, delay: .4, rope: 40)),
            const Positioned(right: 440, top: 46, child: Lantern(size: 24, color: Color(0xFFE2582A), delay: .8, rope: 34)),
            ListView(padding: const EdgeInsets.only(bottom: 28), children: [
              header,
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 50, 28, 0),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      salam,
                      const SizedBox(height: 46),
                      bags,
                    ]),
                  ),
                  const SizedBox(width: 28),
                  SizedBox(
                    width: 380,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      const SizedBox(height: 8),
                      FadeSlideIn(delay: 60, child: Image.asset('assets/img/logo.webp', height: 170)),
                      const SizedBox(height: 18),
                      kartu,
                      const SizedBox(height: 26),
                      papan,
                      const SizedBox(height: 16),
                      FadeSlideIn(delay: 260, child: _MisiMini()),
                    ]),
                  ),
                ]),
              ),
            ]),
          ]);
        }
        return Stack(children: [
          const Positioned(left: 0, right: 0, top: 70, child: BulbString()),
          const Positioned(left: 186, top: 40, child: Lantern(size: 13, delay: .4, rope: 30)),
          const Positioned(left: 250, top: 46, child: Lantern(size: 16, color: Color(0xFFE2582A), delay: .8, rope: 30)),
          ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              header,
              Padding(padding: const EdgeInsets.fromLTRB(22, 34, 22, 0), child: salam),
              const SizedBox(height: 40),
              bags,
              Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: kartu),
              Padding(padding: const EdgeInsets.fromLTRB(16, 22, 16, 0), child: papan),
            ],
          ),
        ]);
      }),
    );
  }
}

/// Urutan perhatian: ikan yang paling butuh dirawat tampil duluan.
int warnaSkor(Ikan f) => f.sakit != null ? 0 : (f.kenyang < 40 || f.air < 50) ? 1 : 2;

class _MisiMini extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final m = app.misiList.firstWhere((x) => !app.mKlaim.contains(x.$1), orElse: () => app.misiList.last);
    return Pressable(
      onTap: () => goTab(context, 2),
      child: Panel(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          const IconBox('spark'),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Misi hari ini', style: body(12.5, w: FontWeight.w800, color: C.gold)),
              Text(m.$2, style: body(14.5, w: FontWeight.w700, color: C.white)),
              const SizedBox(height: 6),
              Bar(m.$3 / m.$4 * 100, C.gold, height: 6),
            ]),
          ),
          const SizedBox(width: 10),
          Text('${m.$3 > m.$4 ? m.$4 : m.$3}/${m.$4}', style: body(14, w: FontWeight.w800, color: C.white)),
        ]),
      ),
    );
  }
}

class _AjakanGratis extends StatelessWidget {
  final bool gratis;
  const _AjakanGratis({required this.gratis});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () async {
          if (!await perluMasuk(context, 'Memelihara cupang butuh akun.')) return;
          if (context.mounted) Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LapakScreen()));
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(gradient: paperGradient, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x59000000), blurRadius: 34, offset: Offset(0, 14))]),
          child: Row(children: [
            SizedBox(width: 66, height: 54, child: FishImg(jenisById('dumbo'), width: 66, hidup: true)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(gratis ? 'Pilih satu, gratis' : 'Tambah teman baru', style: body(15.5, w: FontWeight.w800, color: C.ink)),
                Text(gratis ? 'Cupang pertamamu menunggu' : '${jenisList.length} jenis di lapak', style: body(13, color: C.inkSoft)),
              ]),
            ),
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: C.red, boxShadow: [BoxShadow(color: Color(0x80C0392B), blurRadius: 14, offset: Offset(0, 6))]),
              alignment: Alignment.center,
              child: const Ico('arrow', size: 19, color: C.paper, stroke: 2.2),
            ),
          ]),
        ),
      );
}

class _KartuRawat extends StatelessWidget {
  final Ikan f;
  const _KartuRawat(this.f);
  @override
  Widget build(BuildContext context) {
    final j = jenisById(f.jenis);
    Widget stat(String l, double v, Color c) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$l ${v.round()}%', style: body(12, w: FontWeight.w700, color: v < 30 ? C.danger : C.inkSoft)),
            const SizedBox(height: 4),
            Bar(v, v < 30 ? C.danger : c, height: 6),
          ]),
        );
    return Pressable(
      onTap: () => goTab(context, 1),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(gradient: paperGradient, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x59000000), blurRadius: 34, offset: Offset(0, 14))]),
        child: Column(children: [
          Row(children: [
            SizedBox(width: 70, height: 56, child: FishImg(j, width: 70, hidup: true)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(f.sakit != null ? '${f.nama} sedang sakit' : 'Rawat ${f.nama}', style: body(15.5, w: FontWeight.w800, color: f.sakit != null ? C.red : C.ink)),
                Text('${j.nama} · hari ke-${f.hari}', style: body(13, color: C.inkSoft)),
              ]),
            ),
            const Ico('arrow', size: 20, color: C.red, stroke: 2.2),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            stat('Sehat', f.kesehatan, C.red),
            const SizedBox(width: 10),
            stat('Kenyang', f.kenyang, const Color(0xFFD8901E)),
            const SizedBox(width: 10),
            stat('Air', f.air, const Color(0xFF6FA36A)),
          ]),
        ]),
      ),
    );
  }
}

class _PapanTips extends StatelessWidget {
  final String tip;
  const _PapanTips({required this.tip});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PanduanScreen())),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 28, top: -14, child: Container(width: 2, height: 14, color: const Color(0xFFBFA672))),
          Positioned(right: 28, top: -14, child: Container(width: 2, height: 14, color: const Color(0xFFBFA672))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF8A5A2B), Color(0xFF5E3A18)]),
              border: Border.all(color: const Color(0xFFA8763A)),
              boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 20, offset: Offset(0, 10))],
            ),
            child: Row(children: [
              Container(width: 38, height: 38, decoration: const BoxDecoration(shape: BoxShape.circle, color: C.gold), alignment: Alignment.center, child: const Ico('book', size: 19, color: C.ink)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Tips hari ini', style: body(12, w: FontWeight.w800, color: C.goldLight)),
                  Text(tip, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(14, w: FontWeight.w700, color: C.white)),
                ]),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(11, 6, 8, 6),
                decoration: BoxDecoration(color: C.paper2, borderRadius: BorderRadius.circular(999)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('Panduan', style: body(13, w: FontWeight.w800, color: C.ink)),
                  const Ico('chevR', size: 14, color: C.ink, stroke: 2.2),
                ]),
              ),
            ]),
          ),
        ]),
      );
}
