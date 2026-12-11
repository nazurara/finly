import 'dart:math';

import 'package:flutter/material.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'detail.dart';

class LapakScreen extends StatefulWidget {
  const LapakScreen({super.key});
  @override
  State<LapakScreen> createState() => _LapakScreenState();
}

class _LapakScreenState extends State<LapakScreen> {
  String _f = 'Semua';
  static const _filters = ['Semua', 'Solid', 'Halfmoon', 'Plakat', 'Mudah dirawat', 'Favorit'];

  bool _cocok(Jenis j) => switch (_f) {
        'Solid' => j.solid,
        'Halfmoon' => j.keluarga == 'Halfmoon',
        'Plakat' => j.keluarga == 'Plakat',
        'Mudah dirawat' => j.rawat == 'Mudah',
        'Favorit' => app.favorit.contains(j.id),
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final solid = jenisList.where((j) => j.solid).toList();
    final lain = jenisList.where((j) => !j.solid).toList();
    final hasil = jenisList.where(_cocok).toList();
    return Scaffold(
      body: NightBg(
        child: SafeArea(
          bottom: false,
          child: Bound(
            max: 1100,
            child: ListenableBuilder(
            listenable: app,
            builder: (context, _) => CustomScrollView(slivers: [
              SliverToBoxAdapter(child: ScreenHeader('Lapak cupang', back: true)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(gradient: paperGradient, borderRadius: BorderRadius.circular(18)),
                    child: Row(children: [
                      Container(width: 40, height: 40, decoration: BoxDecoration(color: C.red, borderRadius: BorderRadius.circular(12)), alignment: Alignment.center, child: const Ico('heart', size: 20, color: C.paper, stroke: 2.2)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(app.gratis ? 'Cupang pertamamu gratis' : 'Koinmu ${fmt(app.koin)}', style: body(14.5, w: FontWeight.w800, color: C.ink)),
                          Text('${jenisList.length} jenis menunggu. Pilih yang sifatnya cocok.', style: body(13, color: C.inkSoft)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => Pill(i == 0 ? 'Semua ${jenisList.length}' : _filters[i], on: _f == _filters[i], onTap: () => setState(() => _f = _filters[i])),
                  ),
                ),
              ),
              if (_f == 'Semua') ...[
                _sec('Solid, satu warna', 'geser untuk lihat ${solid.length}'),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 182,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      itemCount: solid.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => SizedBox(width: 152, child: FishCard(solid[i], photoH: 104)),
                    ),
                  ),
                ),
                _sec('Semua jenis', '${lain.length} jenis'),
                _grid(lain),
              ] else ...[
                _sec(_f, '${hasil.length} jenis'),
                if (hasil.isEmpty)
                  SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(18), child: Text('Belum ada. Tekan ikon hati di halaman detail untuk menyimpan favorit.', style: body(14, color: C.mute)))),
                _grid(hasil),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ]),
          ),
          ),
        ),
      ),
    );
  }

  Widget _sec(String t, String sub) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: Text(t, style: body(16, w: FontWeight.w800, color: C.white))),
            Text(sub, style: body(12.5, color: C.mute)),
          ]),
        ),
      );

  Widget _grid(List<Jenis> list) => SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: max(2, min(5, ((min(MediaQuery.sizeOf(context).width, 1100.0) - 36) / 190).floor())), crossAxisSpacing: 12, mainAxisSpacing: 12, mainAxisExtent: 182),
          delegate: SliverChildBuilderDelegate((_, i) => FishCard(list[i]), childCount: list.length),
        ),
      );
}

class FishCard extends StatelessWidget {
  final Jenis j;
  final double photoH;
  const FishCard(this.j, {super.key, this.photoH = 118});
  @override
  Widget build(BuildContext context) {
    final mudah = j.rawat == 'Mudah';
    return Semantics(
      button: true,
      label: '${j.nama}, sifat ${j.sifat}, rawat ${j.rawat.toLowerCase()}',
      child: Pressable(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(j))),
        hover: 1.04,
        builder: (_, h) => AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: h ? [BoxShadow(color: alpha(C.gold, .35), blurRadius: 24, offset: const Offset(0, 8))] : const [],
          ),
          child: Panel(
          border: h ? alpha(C.gold, .8) : null,
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                height: photoH,
                child: WarmStage(
                  child: Stack(fit: StackFit.expand, children: [
                    Padding(padding: const EdgeInsets.fromLTRB(8, 10, 8, 14), child: AnimatedScale(scale: h ? 1.1 : 1, duration: const Duration(milliseconds: 380), curve: Curves.easeOutBack, child: FishImg(j, hidup: true))),
                    Positioned(left: 8, top: 8, child: Tag(j.sifat)),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x991E0406)),
                        alignment: Alignment.center,
                        child: Text(j.jantan ? '♂' : '♀', style: body(13, color: C.white)),
                      ),
                    ),
                    if (app.favorit.contains(j.id)) const Positioned(right: 10, bottom: 8, child: Ico('heart', size: 16, color: C.goldLight, stroke: 2.4)),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 9, 11, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(j.nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(14, w: FontWeight.w700, color: C.white)),
                  const SizedBox(height: 3),
                  Row(children: [
                    Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, color: mudah ? C.leaf : C.gold)),
                    const SizedBox(width: 5),
                    Text('Rawat ${j.rawat.toLowerCase()}', style: body(12.5, color: C.mute)),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
        ),
      ),
    );
  }
}
