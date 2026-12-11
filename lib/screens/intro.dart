import 'dart:math';

import 'package:flutter/material.dart';

import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login.dart';
import 'splash.dart' show fadeRoute;
import 'wadah_art.dart';

/// Tiga halaman pembuka yang bisa digeser sebelum login.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pc = PageController();
  double _page = 0;

  static const _isi = [
    ('Selamat datang di pasar malam', 'Puluhan cupang menunggu di kantong-kantong lapak. Pilih satu yang sifatnya cocok, gratis untuk yang pertama.'),
    ('Rawat setiap hari', 'Cupangmu tinggal di toples di atas meja. Tekan toplesnya untuk mendekat, beri makan, ganti air, dan obati kalau sakit.'),
    ('Main & tumbuh bersama', 'Kumpulkan koin dari mini game dan lampion harian, lalu upgrade sampai rak penuh akuarium bermesin.'),
  ];

  @override
  void initState() {
    super.initState();
    _pc.addListener(() => setState(() => _page = _pc.page ?? 0));
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _selesai() {
    app.introDone = true;
    app.save();
    navKey.currentState?.pushReplacement(fadeRoute(const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final last = _page > 1.5;
    return Scaffold(
      body: NightBg(
        child: SafeArea(
          child: Bound(
            max: 560,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
                child: Row(children: [
                  Image.asset('assets/img/logo.webp', height: 44),
                  const Spacer(),
                  AnimatedOpacity(
                    opacity: last ? 0 : 1,
                    duration: const Duration(milliseconds: 250),
                    child: TextButton(onPressed: last ? null : _selesai, child: Text('Lewati', style: body(14, w: FontWeight.w700, color: C.mute))),
                  ),
                ]),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pc,
                  itemCount: 3,
                  itemBuilder: (_, i) {
                    final d = (_page - i).clamp(-1, 1).toDouble();
                    return Opacity(
                      opacity: (1 - d.abs() * .7).clamp(0, 1).toDouble(),
                      child: Column(children: [
                        Expanded(
                          child: Transform.translate(
                            offset: Offset(d * -60, 0),
                            child: Center(child: [const _ArtLapak(), const _ArtToples(), const _ArtMain()][i]),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(28, 0, 28, 0),
                          child: Transform.translate(
                            offset: Offset(d * -24, 0),
                            child: Column(children: [
                              Text(_isi[i].$1, textAlign: TextAlign.center, style: display(32)),
                              const SizedBox(height: 12),
                              Text(_isi[i].$2, textAlign: TextAlign.center, style: body(15.5, color: const Color(0xFFF0D9C8), height: 1.5)),
                            ]),
                          ),
                        ),
                      ]),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < 3; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: (_page - i).abs() < .5 ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(color: (_page - i).abs() < .5 ? C.gold : alpha(C.cream, .3), borderRadius: BorderRadius.circular(9)),
                  ),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                child: GoldButton(
                  last ? 'Mulai sekarang' : 'Lanjut',
                  height: 56,
                  onTap: () => last ? _selesai() : _pc.nextPage(duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _ArtLapak extends StatelessWidget {
  const _ArtLapak();
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 340,
        height: 300,
        child: Stack(clipBehavior: Clip.none, children: [
          const Positioned(left: 0, right: 0, top: 0, child: BulbString()),
          const Positioned(left: 0, right: 0, top: 40, child: Bamboo()),
          Positioned(
            left: 8,
            right: 8,
            top: 48,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
              HangingBag(jenisById('hmyellow'), rope: 18, delay: .1),
              HangingBag(jenisById('koi'), rope: 40, delay: .5),
              HangingBag(jenisById('hmmagenta'), rope: 12, delay: .8),
            ]),
          ),
        ]),
      );
}

class _ArtToples extends StatelessWidget {
  const _ArtToples();
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 320,
        height: 280,
        child: Stack(alignment: Alignment.bottomCenter, children: [
          Positioned(
            top: 10,
            child: Container(
              width: 240,
              height: 240,
              decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0x66FFC864), Color(0x00FFC864)])),
            ),
          ),
          Positioned(left: 20, right: 20, bottom: 18, child: const MejaPapan(height: 26)),
          Positioned(bottom: 44, child: WadahArt(level: 0, jenis: jenisById('koi'), width: 150, hidup: true)),
          Positioned(
            right: 30,
            top: 40,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: C.paper, borderRadius: BorderRadius.circular(999)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Ico('bowl', size: 14, color: C.ink, stroke: 2.4),
                const SizedBox(width: 5),
                Text('Waktunya makan', style: body(12.5, w: FontWeight.w800, color: C.ink)),
              ]),
            ),
          ),
        ]),
      );
}

class _ArtMain extends StatefulWidget {
  const _ArtMain();
  @override
  State<_ArtMain> createState() => _ArtMainState();
}

class _ArtMainState extends State<_ArtMain> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final t = _c.value * 2 * pi;
          return SizedBox(
            width: 320,
            height: 280,
            child: Stack(alignment: Alignment.center, children: [
              for (var i = 0; i < 6; i++)
                Transform.translate(
                  offset: Offset(cos(t + i) * 120, sin(t * 1.3 + i * 2) * 90),
                  child: Opacity(opacity: .85, child: GoldCoin(size: 26 + (i % 3) * 8.0, spin: false)),
                ),
              Transform.scale(scale: 1 + sin(t * 2) * .04, child: WadahArt(level: 4, jenis: jenisById('hmmagenta'), width: 230, hidup: true)),
            ]),
          );
        },
      );
}
