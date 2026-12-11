import 'package:flutter/material.dart';

import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'beri_nama.dart';
import 'login.dart';

class DetailScreen extends StatelessWidget {
  final Jenis j;
  const DetailScreen(this.j, {super.key});

  Future<void> _pelihara(BuildContext context) async {
    if (!await perluMasuk(context, 'Memelihara cupang butuh akun.')) return;
    if (!context.mounted) return;
    if (app.rakPenuh) {
      final r = app.rakNow;
      final ok = await confirmDialog(context, title: '${r.nama} penuh', message: '${r.nama} hanya muat ${r.slot} wadah. Upgrade rak di tab Cupang supaya ada tempat untuk toples baru.', ok: 'Lihat rak');
      if (ok == true && context.mounted) goTab(context, 1);
      return;
    }
    final h = app.hargaAdopsi(j);
    if (app.koin < h) {
      final ok = await confirmDialog(context, title: 'Koin belum cukup', message: '${j.nama} butuh ${fmt(h)} koin. Koinmu ${fmt(app.koin)}. Main dulu untuk menambah koin.', ok: 'Ke Main');
      if (ok == true && context.mounted) goTab(context, 2);
      return;
    }
    if (context.mounted) Navigator.of(context).push(MaterialPageRoute(builder: (_) => BeriNamaScreen(j)));
  }

  /// Laptop: foto di kiri, info di kanan. HP: foto di atas, info di bawah.
  List<Widget> _tata(bool wide, List<Widget> kids) {
    if (!wide) return kids;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(28), child: kids[0])),
          const SizedBox(width: 8),
          Expanded(child: Padding(padding: const EdgeInsets.only(top: 30), child: kids[1])),
        ]),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final m = j.mirip != null ? jenisById(j.mirip!) : null;
    Widget tile(String i, Tone t, String l, String v) => Expanded(
          child: Panel(
            padding: const EdgeInsets.fromLTRB(10, 11, 10, 11),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              IconBox(i, tone: t, size: 32, radius: 10, iconSize: 16),
              const SizedBox(height: 6),
              Text(l, style: body(12, color: C.mute)),
              Text(v, style: body(14, w: FontWeight.w700, color: C.white)),
            ]),
          ),
        );
    Widget info(String t, String isi) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Panel(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: body(14.5, w: FontWeight.w700, color: C.white)),
              const SizedBox(height: 5),
              Text(isi, style: body(13.5, color: C.mute, height: 1.45)),
            ]),
          ),
        );
    return Scaffold(
      body: NightBg(
        embers: false,
        child: ListenableBuilder(
          listenable: app,
          builder: (context, _) {
            final fav = app.favorit.contains(j.id);
            final h = app.hargaAdopsi(j);
            final wide = MediaQuery.sizeOf(context).width >= 900;
            return Bound(max: wide ? 1100 : kContentMax, child: Stack(children: [
              ListView(padding: const EdgeInsets.only(bottom: 120), children: _tata(wide, [
                SizedBox(
                  height: wide ? 520 : 320,
                  child: WarmStage(
                    child: Stack(fit: StackFit.expand, children: [
                      Padding(padding: const EdgeInsets.fromLTRB(26, 70, 26, 40), child: FishImg(j, hidup: true)),
                      const Positioned(left: 0, right: 0, bottom: 0, height: 80, child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x003A0A0B), C.bgDeep])))),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            RoundIconButton('chevL', 'Kembali', () => Navigator.of(context).maybePop()),
                            const Spacer(),
                            RoundIconButton(fav ? 'check' : 'heart', fav ? 'Hapus dari favorit' : 'Simpan ke favorit', () {
                              app.toggleFavorit(j.id);
                              toast(context, fav ? '${j.nama} dihapus dari favorit' : '${j.nama} disimpan ke favorit');
                            }),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      Tag(j.sifat),
                      Tag(j.jantan ? '♂ Jantan' : '♀ Betina', bg: const Color(0x59000000), fg: C.cream),
                      Tag(j.keluarga, bg: const Color(0x59000000), fg: C.cream),
                      if (j.solid) const Tag('Solid', bg: Color(0x59000000), fg: C.cream),
                    ]),
                    const SizedBox(height: 10),
                    Text(j.nama, style: display(36)),
                    const SizedBox(height: 8),
                    Text(j.ds, style: body(14.5, color: C.mute, height: 1.45)),
                    const SizedBox(height: 14),
                    Row(children: [
                      tile('tank', Tone.gold, 'Akuarium', 'Min. 20 L'),
                      const SizedBox(width: 10),
                      tile('thermo', Tone.coral, 'Suhu air', '25–28 °C'),
                      const SizedBox(width: 10),
                      tile('bowl', Tone.leaf, 'Perawatan', j.rawat),
                    ]),
                    info('Kenapa perawatannya ${j.rawat.toLowerCase()}?', j.alasan),
                    info('Ciri khas', j.ciri),
                    info('Asal-usul', j.asal),
                    if (m != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Pressable(
                          onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => DetailScreen(m))),
                          child: Panel(
                            padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
                            child: Row(children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(width: 74, height: 56, child: WarmStage(child: Padding(padding: const EdgeInsets.all(5), child: FishImg(m)))),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Sering tertukar dengan', style: body(12, w: FontWeight.w700, color: C.gold)),
                                  Text(m.nama, style: body(14.5, w: FontWeight.w700, color: C.white)),
                                  Text(m.keluarga == j.keluarga ? 'Bedanya ada di warna dan corak.' : '${m.nama} termasuk ${m.keluarga}.', style: body(12.5, color: C.mute)),
                                ]),
                              ),
                              const Chevron(),
                            ]),
                          ),
                        ),
                      ),
                  ]),
                ),
              ])),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(18, 14, 18, 14 + MediaQuery.of(context).padding.bottom),
                  decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x001A0304), Color(0xFF1A0304)], stops: [0, .3])),
                  child: Row(children: [
                    Expanded(flex: 10, child: LineButton(fav ? 'Favorit' : 'Simpan', icon: 'heart', onTap: () => app.toggleFavorit(j.id))),
                    const SizedBox(width: 10),
                    Expanded(flex: 17, child: GoldButton(h == 0 ? 'Pelihara, gratis' : 'Pelihara · ${fmt(h)} koin', onTap: () => _pelihara(context))),
                  ]),
                ),
              ),
            ]));
          },
        ),
      ),
    );
  }
}
