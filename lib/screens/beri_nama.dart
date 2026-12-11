import 'dart:math';

import 'package:flutter/material.dart';

import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class BeriNamaScreen extends StatefulWidget {
  final Jenis j;
  const BeriNamaScreen(this.j, {super.key});
  @override
  State<BeriNamaScreen> createState() => _BeriNamaScreenState();
}

class _BeriNamaScreenState extends State<BeriNamaScreen> {
  static const _nama = [
    'Mochi', 'Bara', 'Kopi', 'Sirip', 'Jeruk', 'Ombak', 'Nemo', 'Luna', 'Koko', 'Bubu', 'Cimol', 'Boba', 'Senja', 'Mutiara',
    'Pelangi', 'Gembul', 'Riri', 'Sakura', 'Toto', 'Lili', 'Bima', 'Zuzu', 'Keju', 'Permen', 'Cilok', 'Dodol', 'Bintang',
    'Rembulan', 'Melati', 'Batik', 'Kenari', 'Pudding', 'Kiwi', 'Coklat', 'Marni', 'Tahu', 'Lumpia', 'Kerupuk', 'Ciko', 'Nala',
  ];
  final _r = Random();
  late List<String> _saran = _acak3();
  late final TextEditingController _c = TextEditingController(text: _saran.first);
  double _putar = 0;

  /// 3 saran nama acak yang belum dipakai cupang lain.
  List<String> _acak3() {
    final bebas = _nama.where((n) => !app.ikan.any((f) => f.nama == n)).toList()..shuffle(_r);
    if (bebas.length < 3) bebas.addAll(['Mochi', 'Bara', 'Kopi'].where((n) => !bebas.contains(n)));
    return bebas.take(3).toList();
  }

  void _kocok() {
    setState(() {
      _putar += 1;
      _saran = _acak3();
      _c.text = _saran.first;
      _c.selection = TextSelection.collapsed(offset: _c.text.length);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _sambut() {
    final f = app.adopsi(widget.j, _c.text);
    final pertama = app.tutorial;
    app.tutorial = false;
    app.save();
    goTab(context, 1);
    final ctx = navKey.currentContext;
    if (ctx != null) {
      toast(ctx, '${f.nama} sudah di akuarium!');
      if (pertama) _tutorial(ctx);
    }
  }

  void _tutorial(BuildContext ctx) {
    Widget row(String i, Tone t, String b, String s) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [
            IconBox(i, tone: t),
            const SizedBox(width: 12),
            Expanded(child: Text.rich(TextSpan(children: [TextSpan(text: '$b ', style: body(14, w: FontWeight.w800, color: C.white)), TextSpan(text: s)]), style: body(14, color: C.mute, height: 1.35))),
          ]),
        );
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!ctx.mounted) return;
      showSheet(ctx, (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            sheetTitle('Cara merawat', 'Cupangmu sekarang tinggal di toples di atas meja.'),
            row('bowl', Tone.gold, 'Beri makan', 'saat bar kenyang turun. Jangan saat masih kenyang.'),
            row('drop', Tone.cream, 'Ganti air', 'saat air bersih turun. Air kotor memicu penyakit.'),
            row('pill', Tone.coral, 'Obati', 'sesuai penyakitnya. Kalau dibiarkan, cupang bisa mati.'),
            row('mirror', Tone.leaf, 'Ajak main', 'dengan cermin atau elus kaca supaya tidak bosan.'),
            row('zoom', Tone.gold, 'Ketuk toplesnya', 'di rak untuk mendekat. Tahan lalu geser untuk memindah.'),
            Text(app.demo ? 'Mode demo aktif: 1 menit = 1 jam di simulasi. Bisa diubah di Akun.' : 'Waktu berjalan nyata.', style: body(12.5, color: C.mute)),
            const SizedBox(height: 14),
            GoldButton('Mengerti', onTap: () => Navigator.pop(c)),
          ]));
    });
  }

  @override
  Widget build(BuildContext context) {
    final j = widget.j;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: NightBg(
        child: SafeArea(
          child: Bound(child: Column(children: [
            const ScreenHeader('Beri nama', back: true, coin: false),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 18), children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox(
                    height: 240,
                    child: WarmStage(
                      child: Stack(fit: StackFit.expand, children: [
                        ClipPath(
                          clipper: _Cone(),
                          child: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x73FFE2A0), Color(0x00FFE2A0)]))),
                        ),
                        Padding(padding: const EdgeInsets.fromLTRB(60, 40, 60, 40), child: FishImg(j, hidup: true)),
                        Positioned(left: 14, top: 14, child: Tag('${j.nama} · ${j.sifat}')),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text('Siapa namanya?', style: display(26)),
                const SizedBox(height: 6),
                Text('Nama ini muncul di akuarium dan pengingat makan.', style: body(14, color: C.mute)),
                const SizedBox(height: 14),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: TextField(
                  controller: _c,
                  maxLength: 12,
                  textCapitalization: TextCapitalization.words,
                  style: display(24, shadow: false),
                  cursorColor: C.gold,
                  decoration: InputDecoration(
                    labelText: 'Nama cupang',
                    labelStyle: body(13, color: C.mute),
                    counterStyle: body(12, color: C.mute),
                    filled: true,
                    fillColor: const Color(0x59000000),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: alpha(C.gold, .5), width: 2)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.gold, width: 2)),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                  ),
                  const SizedBox(width: 10),
                  Semantics(
                    button: true,
                    label: 'Acak nama',
                    child: Pressable(
                      onTap: _kocok,
                      scale: .9,
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          gradient: goldGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: alpha(C.goldDeep, .35), blurRadius: 16, offset: const Offset(0, 6))],
                        ),
                        alignment: Alignment.center,
                        child: AnimatedRotation(
                          turns: _putar,
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutBack,
                          child: const Ico('dice', size: 28, color: C.ink, stroke: 2),
                        ),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 4),
                Text('Saran nama', style: body(12.5, w: FontWeight.w700, color: C.mute)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final s in _saran)
                    Pill(s, on: _c.text == s, onTap: () => setState(() {
                          _c.text = s;
                          _c.selection = TextSelection.collapsed(offset: s.length);
                        })),
                ]),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
              child: GoldButton('Sambut ${_c.text.trim().isEmpty ? 'dia' : _c.text.trim()} ke akuarium', height: 56, onTap: _sambut),
            ),
          ])),
        ),
      ),
    );
  }
}

class _Cone extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(s.width * .44, 0)
    ..lineTo(s.width * .56, 0)
    ..lineTo(s.width * .85, s.height)
    ..lineTo(s.width * .15, s.height)
    ..close();
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
