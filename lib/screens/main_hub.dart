import 'dart:math';

import 'package:flutter/material.dart';

import '../data.dart';
import '../games/games.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login.dart';

class MainHubScreen extends StatelessWidget {
  const MainHubScreen({super.key});

  Future<void> _play(BuildContext context, String id) async {
    if (id == 'kontes' && !app.ikan.any((f) => f.dewasa)) {
      final ok = await confirmDialog(context,
          title: 'Butuh cupang dewasa',
          message: 'Kontes Cupang hanya untuk cupang dewasa. Rawat cupangmu sampai dewasa. Artemia membuat cupang tumbuh lebih cepat.',
          ok: app.ikan.isEmpty ? 'Pilih cupang' : 'Ke akuarium');
      if (ok == true && context.mounted) goTab(context, 1);
      return;
    }
    if (!app.masuk) {
      final pilih = await confirmDialog(
        context,
        title: 'Main sebagai tamu?',
        message: 'Kalau kamu lanjut, koin dan skor dari permainan ini tidak akan tersimpan. Masuk dulu supaya hasilnya masuk ke akunmu.',
        ok: 'Masuk atau daftar',
        batal: 'Tetap main',
      );
      if (!context.mounted || pilih == null) return;
      if (pilih) {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen(dariGerbang: true)));
        return;
      }
    }
    if (!app.pakaiEnergi()) {
      if (context.mounted) {
        await confirmDialog(context, title: 'Energi habis', message: 'Energi terisi lagi seiring waktu. Sambil menunggu, rawat cupangmu dulu.', ok: 'Oke');
      }
      return;
    }
    if (context.mounted) Navigator.of(context).push(MaterialPageRoute(builder: (_) => GameScreen(id)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final misi = app.misiList.firstWhere((m) => !app.mKlaim.contains(m.$1), orElse: () => app.misiList.last);
        final siap = misi.$3 >= misi.$4 && !app.mKlaim.contains(misi.$1);
        final s = app.detikEnergi;
        final adaDewasa = app.ikan.any((f) => f.dewasa);
        return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          const ScreenHeader('Main'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [C.paper, Color(0xFFFFDDAA)]), borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 30, offset: Offset(0, 12))]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Ico('spark', size: 13, color: C.red, stroke: 2.4),
                  const SizedBox(width: 5),
                  Expanded(child: Text('Misi hari ini', style: body(12.5, w: FontWeight.w800, color: C.red))),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MisiScreen())),
                    child: Text('Semua misi', style: body(12.5, w: FontWeight.w800, color: C.red)),
                  ),
                ]),
                const SizedBox(height: 4),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(child: Text(misi.$2, style: display(21, color: C.ink, shadow: false))),
                  Text('${min(misi.$3, misi.$4)}/${misi.$4} · ${misi.$5} koin', style: body(13, w: FontWeight.w700, color: C.inkSoft)),
                ]),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: LinearProgressIndicator(value: min(1.0, misi.$3 / misi.$4), minHeight: 7, backgroundColor: const Color(0x264A0A0D), color: C.red),
                ),
                if (siap) ...[
                  const SizedBox(height: 10),
                  GoldButton('Klaim ${misi.$5} koin', height: 44, onTap: () => toast(context, '+${app.klaimMisi(misi.$1)} koin')),
                ],
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: Row(children: [
              const Ico('bolt', size: 16, color: C.gold, stroke: 2.2),
              const SizedBox(width: 6),
              Text('Energi ${app.energi}/5', style: body(13.5, w: FontWeight.w800, color: C.white)),
              const SizedBox(width: 10),
              Expanded(
                child: Row(children: [
                  for (var i = 0; i < 5; i++)
                    Expanded(
                      child: Container(
                        height: 14,
                        margin: EdgeInsets.only(right: i < 4 ? 5 : 0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          gradient: i < app.energi ? const RadialGradient(center: Alignment(0, -.3), colors: [Color(0xFFFFF1BF), C.goldDeep], stops: [0, .75]) : null,
                          color: i < app.energi ? null : const Color(0x66000000),
                          border: i < app.energi ? null : Border.all(color: alpha(C.gold, .25)),
                          boxShadow: i < app.energi ? const [BoxShadow(color: Color(0x8CFFAA3C), blurRadius: 10)] : null,
                        ),
                      ),
                    ),
                ]),
              ),
              const SizedBox(width: 10),
              Text(s > 0 ? '+1 ${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}' : 'penuh', style: body(12, color: C.mute)),
            ]),
          ),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 18), child: SectionTitle('Pilih permainan', padding: EdgeInsets.fromLTRB(0, 16, 0, 10))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(children: [
              if (MediaQuery.sizeOf(context).width >= 600)
                Row(children: [
                  Expanded(child: _GameCard(games[0], art: const _ArtBubbles(), bg: const [Color(0xFFC8642A), Color(0xFF5E1A10)], onTap: () => _play(context, 'gelembung'))),
                  const SizedBox(width: 10),
                  Expanded(child: _GameCard(games[1], art: const _ArtBasket(), bg: const [Color(0xFF8A6A2A), Color(0xFF3E2A0E)], onTap: () => _play(context, 'pelet'))),
                  const SizedBox(width: 10),
                  Expanded(child: _GameCard(games[2], art: _ArtFish(), bg: const [Color(0xFFA83A3A), Color(0xFF4A0B0E)], onTap: () => _play(context, 'sirip'))),
                  const SizedBox(width: 10),
                  Expanded(child: _GameCard(games[3], art: const _ArtLarva(), bg: const [Color(0xFF7A8A3A), Color(0xFF2E3A12)], onTap: () => _play(context, 'buru'))),
                ])
              else ...[
              Row(children: [
                Expanded(child: _GameCard(games[0], art: const _ArtBubbles(), bg: const [Color(0xFFC8642A), Color(0xFF5E1A10)], onTap: () => _play(context, 'gelembung'))),
                const SizedBox(width: 10),
                Expanded(child: _GameCard(games[1], art: const _ArtBasket(), bg: const [Color(0xFF8A6A2A), Color(0xFF3E2A0E)], onTap: () => _play(context, 'pelet'))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _GameCard(games[2], art: _ArtFish(), bg: const [Color(0xFFA83A3A), Color(0xFF4A0B0E)], onTap: () => _play(context, 'sirip'))),
                const SizedBox(width: 10),
                Expanded(child: _GameCard(games[3], art: const _ArtLarva(), bg: const [Color(0xFF7A8A3A), Color(0xFF2E3A12)], onTap: () => _play(context, 'buru'))),
              ]),
              ],
              const SizedBox(height: 10),
              _GameCard(games[4],
                  wide: true,
                  locked: !adaDewasa,
                  desc: adaDewasa ? null : 'Butuh cupang dewasa',
                  art: _ArtContest(),
                  bg: const [Color(0xFF3A080B), Color(0xFFA3262A)],
                  onTap: () => _play(context, 'kontes')),
              const SizedBox(height: 12),
              Row(children: [
                const Ico('lock', size: 14, color: C.gold, stroke: 2.2),
                const SizedBox(width: 8),
                Expanded(child: Text.rich(TextSpan(children: [const TextSpan(text: 'Segera hadir: '), TextSpan(text: 'Susun Sarang Busa', style: body(13, w: FontWeight.w700, color: C.cream)), const TextSpan(text: ' dan '), TextSpan(text: 'Arus Deras', style: body(13, w: FontWeight.w700, color: C.cream))]), style: body(13, color: C.mute))),
              ]),
            ]),
          ),
        ]);
      },
    );
  }
}

class _GameCard extends StatelessWidget {
  final GameInfo g;
  final Widget art;
  final List<Color> bg;
  final VoidCallback onTap;
  final bool wide, locked;
  final String? desc;
  const _GameCard(this.g, {required this.art, required this.bg, required this.onTap, this.wide = false, this.locked = false, this.desc});
  @override
  Widget build(BuildContext context) {
    final best = app.best[g.id];
    return Semantics(
      button: true,
      label: g.nama,
      child: Pressable(
        onTap: onTap,
        child: Container(
          height: wide ? 112 : 142,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: alpha(C.gold, .3)),
            gradient: wide ? LinearGradient(colors: bg) : RadialGradient(center: const Alignment(-.3, -.4), colors: bg, stops: const [0, .85]),
            boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 22, offset: Offset(0, 10))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Stack(children: [
              Positioned.fill(child: art),
              Positioned(right: 10, top: 10, child: locked ? Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: C.gold, shape: BoxShape.circle), child: const Ico('lock', size: 14, color: C.ink, stroke: 2.4)) : Tag(g.hadiah)),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 22, 12, 10),
                  decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0xE01A0304), Color(0x001A0304)])),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(g.nama, style: body(14.5, w: FontWeight.w800, color: C.white)),
                    Text(desc ?? (best != null ? 'Terbaik ${fmt(best)}' : g.ket), maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12, color: const Color(0xFFF0D9C8))),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _ArtBubbles extends StatelessWidget {
  const _ArtBubbles();
  @override
  Widget build(BuildContext context) => Stack(children: [
        for (final (x, y, z) in [(24.0, 40.0, 26.0), (70.0, 62.0, 16.0), (104.0, 36.0, 34.0), (130.0, 84.0, 12.0), (52.0, 92.0, 18.0)])
          Positioned(left: x, bottom: y, child: BubbleDot(size: z)),
        Positioned(left: 96, top: 30, child: Transform.rotate(angle: -.2, child: Text('pop!', style: display(18, shadow: false)))),
      ]);
}

class _ArtBasket extends StatelessWidget {
  const _ArtBasket();
  @override
  Widget build(BuildContext context) => Stack(children: [
        for (final (x, y) in [(40.0, 16.0), (88.0, 30.0), (120.0, 10.0), (62.0, 44.0)])
          Positioned(left: x, top: y, child: Container(width: 9, height: 9, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFC8792E), boxShadow: [BoxShadow(color: Color(0xFF7A3E12), offset: Offset(-2, -2))]))),
        const Positioned(left: 40, top: 58, child: ProdArt('pelet', size: 80)),
      ]);
}

class _ArtFish extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned(left: 14, top: 8, child: FishImg(jenisById('halfmoon'), width: 116, hidup: true)),
        Positioned(
          left: 118,
          top: 38,
          child: Container(width: 30, height: 30, decoration: const BoxDecoration(shape: BoxShape.circle, color: C.white), alignment: Alignment.center, child: Text('?', style: display(20, color: C.red, shadow: false))),
        ),
      ]);
}

class _ArtLarva extends StatelessWidget {
  const _ArtLarva();
  @override
  Widget build(BuildContext context) => Stack(children: [
        const Positioned(left: 30, top: 12, child: ProdArt('jentik', size: 70)),
        const Positioned(left: 80, top: 34, child: ProdArt('jentik', size: 50)),
        Positioned(
          left: 108,
          top: 56,
          child: Container(width: 34, height: 34, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.white, width: 2.5)), alignment: Alignment.center, child: Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: C.white))),
        ),
      ]);
}

class _ArtContest extends StatelessWidget {
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, c) => Stack(children: [
          Positioned(
            right: 20,
            top: 0,
            bottom: 0,
            width: 180,
            child: ClipPath(clipper: _Cone(), child: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x80FFDC96), Color(0x00FFDC96)])))),
          ),
          Positioned(right: 60, top: 6, child: FishImg(jenisById('cttricolor'), width: 110, hidup: true)),
          const Positioned(right: 14, top: 44, child: Ico('trophy', size: 34, color: C.gold, stroke: 1.8)),
        ]),
      );
}

class _Cone extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(s.width * .42, 0)
    ..lineTo(s.width * .58, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(0, s.height)
    ..close();
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class MisiScreen extends StatelessWidget {
  const MisiScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: NightBg(
          child: SafeArea(
            child: Bound(child: ListenableBuilder(
              listenable: app,
              builder: (context, _) => ListView(padding: const EdgeInsets.only(bottom: 24), children: [
                const ScreenHeader('Misi', back: true),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                  child: Text('Selesaikan misi harian untuk koin tambahan. Misi diulang setiap tengah malam.', style: body(14, color: C.mute, height: 1.4)),
                ),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 18), child: SectionTitle('Harian')),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: RowGroup([
                    for (final m in app.misiList)
                      ListRow(
                        icon: m.$1 == 'makan' ? 'bowl' : m.$1 == 'ganti' ? 'drop' : m.$1 == 'main' ? 'joy' : 'trophy',
                        title: m.$2,
                        sub: '${min(m.$3, m.$4)}/${m.$4} · hadiah ${m.$5} koin',
                        trailing: app.mKlaim.contains(m.$1)
                            ? Text('Diklaim', style: body(12.5, w: FontWeight.w800, color: C.leaf))
                            : m.$3 >= m.$4
                                ? Tag('Klaim')
                                : null,
                        onTap: !app.mKlaim.contains(m.$1) && m.$3 >= m.$4 ? () => toast(context, '+${app.klaimMisi(m.$1)} koin') : null,
                      ),
                  ]),
                ),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 18), child: SectionTitle('Pencapaian')),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: RowGroup([
                    for (final t in ['Rawat cupang dari burayak sampai dewasa', 'Koleksi semua jenis di lapak', 'Sembuhkan 10 cupang sakit', 'Upgrade akuarium sampai Aquascape'])
                      ListRow(icon: 'lock', tone: Tone.cream, title: t, dim: true, trailing: const SoonTag()),
                  ]),
                ),
              ]),
            )),
          ),
        ),
      );
}
