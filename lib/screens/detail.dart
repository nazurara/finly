import 'package:flutter/material.dart';

import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'beri_nama.dart';

class DetailScreen extends StatelessWidget {
  final Jenis j;
  const DetailScreen(this.j, {super.key});

  Future<void> _pelihara(BuildContext context) async {
    final t = app.tankNow;
    if (app.akuariumPenuh) {
      final ok = await confirmDialog(context, title: 'Akuarium penuh', message: '${t.nama} hanya muat ${t.muat} cupang. Upgrade akuarium di Toko.', ok: 'Lihat upgrade');
      if (ok == true && context.mounted) goTab(context, 3);
      return;
    }
    final h = app.hargaAdopsi(j);
    if (app.koin < h) {
      final ok = await confirmDialog(context, title: 'Koin belum cukup', message: '${j.nama} butuh ${fmt(h)} koin. Koinmu ${fmt(app.koin)}. Main dulu untuk menambah koin.', ok: 'Ke Main');
      if (ok == true && context.mounted) goTab(context, 2);
      return;
    }
    if (app.perluSekat(j)) {
      final ok = await confirmDialog(context,
          title: 'Dua jantan akan bertarung',
          message: 'Sudah ada cupang jantan di akuarium. Pasang sekat dulu (150 koin), atau sirip bisa robek dan salah satu bisa mati.',
          ok: 'Tetap lanjut',
          danger: true);
      if (ok != true) return;
    }
    if (context.mounted) Navigator.of(context).push(MaterialPageRoute(builder: (_) => BeriNamaScreen(j)));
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
            return Bound(child: Stack(children: [
              ListView(padding: const EdgeInsets.only(bottom: 120), children: [
                SizedBox(
                  height: 320,
                  child: WarmStage(
                    child: Stack(fit: StackFit.expand, children: [
                      Padding(padding: const EdgeInsets.fromLTRB(26, 70, 26, 40), child: FishImg(j)),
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
              ]),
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
