import 'package:flutter/material.dart';

import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'lapak.dart';
import 'toko.dart' show tokoKategori;

class PanduanScreen extends StatefulWidget {
  final String? bukaPenyakit;
  const PanduanScreen({super.key, this.bukaPenyakit});
  @override
  State<PanduanScreen> createState() => _PanduanScreenState();
}

class _PanduanScreenState extends State<PanduanScreen> {
  late String? _open = widget.bukaPenyakit != null ? 'sehat' : null;
  late String _p = widget.bukaPenyakit ?? 'siripbusuk';

  Widget _acc(String id, String icon, Tone tone, String judul, Widget isi) {
    final open = _open == id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        padding: EdgeInsets.zero,
        border: open ? alpha(C.gold, .55) : null,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Pressable(
            scale: .98,
            onTap: () => setState(() => _open = open ? null : id),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                IconBox(icon, tone: tone, size: 36, radius: 11, iconSize: 17),
                const SizedBox(width: 12),
                Expanded(child: Text(judul, style: body(15, w: FontWeight.w700, color: C.white))),
                AnimatedRotation(turns: open ? .25 : 0, duration: const Duration(milliseconds: 200), child: Ico('chevR', size: 18, color: open ? C.gold : C.mute, stroke: 2.2)),
              ]),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: open ? Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 14), child: isi) : const SizedBox(width: double.infinity),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = penyakitById(_p);
    Widget kv(String k, String v) => Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: alpha(C.gold, .12)))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 92, child: Text(k, style: body(13, color: C.mute))),
            Expanded(child: Text(v, style: body(13.5, w: FontWeight.w600, color: C.white, height: 1.4))),
          ]),
        );
    final sehat = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final x in penyakitList)
          Pressable(
            onTap: () => setState(() => _p = x.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: x.id == _p ? C.red : const Color(0x40000000),
                borderRadius: BorderRadius.circular(10),
                border: x.id == _p ? null : Border.all(color: alpha(C.gold, .22)),
              ),
              child: Text(x.nama, style: body(13, w: x.id == _p ? FontWeight.w800 : FontWeight.w600, color: x.id == _p ? C.white : C.cream)),
            ),
          ),
      ]),
      const SizedBox(height: 12),
      Text(p.nama, style: display(22, shadow: false)),
      const SizedBox(height: 6),
      kv('Penyebab', p.sebab),
      kv('Gejala', p.gejala),
      kv('Penanganan', p.tangani),
      if (p.obat != null) ...[
        const SizedBox(height: 8),
        GoldButton('${itemById(p.obat!).nama} · ${itemById(p.obat!).harga} koin', icon: 'pill', height: 44, onTap: () {
          tokoKategori.value = 'Perawatan';
          goTab(context, 3);
        }),
      ],
    ]);
    return Scaffold(
      body: NightBg(
        child: SafeArea(
          child: Bound(child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            const ScreenHeader('Panduan', back: true),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Text('Cara merawat cupang sungguhan. Aturan di sini juga berlaku untuk cupang di Finly.', style: body(14.5, color: C.mute, height: 1.45)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(children: [
                for (final x in panduanList)
                  _acc(x.id, x.ikon, x.id == 'air' || x.id == 'jantan' || x.id == 'tanda' ? Tone.coral : Tone.gold, x.judul, Text(x.isi, style: body(14, color: C.cream, height: 1.5))),
                _acc('sehat', 'kit', Tone.leaf, 'Penyakit umum', sehat),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
              child: LineButton('Kenali ${jenisList.length} jenis cupang', icon: 'fish', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LapakScreen()))),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Panel(
                padding: const EdgeInsets.all(14),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const IconBox('info', tone: Tone.cream, size: 36, radius: 11, iconSize: 18),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Tahukah kamu?', style: body(12.5, w: FontWeight.w800, color: C.gold)),
                      const SizedBox(height: 3),
                      Text(fakta[DateTime.now().day % fakta.length], style: body(14, color: C.cream, height: 1.45)),
                    ]),
                  ),
                ]),
              ),
            ),
            if (app.koleksi.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                child: Text('Kamu sudah pernah merawat ${app.koleksi.length} dari ${jenisList.length} jenis.', style: body(13, color: C.mute)),
              ),
          ])),
        ),
      ),
    );
  }
}
