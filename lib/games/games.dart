import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Gelembung bulat bening (dipakai di permainan dan kartu permainan).
class BubbleDot extends StatelessWidget {
  final double size;
  final bool gold;
  const BubbleDot({super.key, required this.size, this.gold = false});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: gold ? C.goldLight : const Color(0xD9FFFAEB), width: gold ? 2.5 : 1.6),
          gradient: RadialGradient(
            center: const Alignment(-.4, -.45),
            colors: gold ? const [Color(0xFFFFF6D6), Color(0x80F2B640), Color(0x33F2B640)] : const [Color(0xD9FFFFFF), Color(0x2EFFF0DC), Color(0x0FFFDCB4)],
            stops: const [0, .3, 1],
          ),
          boxShadow: [BoxShadow(color: gold ? const Color(0x80F2B640) : const Color(0x40FFE6BE), blurRadius: 14)],
        ),
      );
}

Jenis _myJenis() {
  if (app.ikan.isEmpty) return jenisById('koi');
  final f = app.ikan.firstWhere((x) => x.dewasa, orElse: () => app.ikan.first);
  return jenisById(f.jenis);
}

/// Halaman permainan: latar akuarium, HUD, lalu salah satu dari 5 permainan.
class GameScreen extends StatefulWidget {
  final String id;
  const GameScreen(this.id, {super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int _round = 0;
  String _hud = '';
  double _bar = 1;
  bool _over = false;

  GameInfo get g => games.firstWhere((x) => x.id == widget.id);

  void _setHud(String s, double bar) {
    if (!mounted || _over) return;
    if (s == _hud && (bar - _bar).abs() < .005) return;
    setState(() {
      _hud = s;
      _bar = bar;
    });
  }

  Future<void> _end(bool win, int skor, String ket) async {
    if (_over) return;
    setState(() => _over = true);
    if (app.suara) HapticFeedback.mediumImpact();
    final koin = app.selesaiMain(widget.id, win, skor);
    final again = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xA6000000),
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF3E0B0E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: alpha(C.gold, .4))),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(color: win ? alpha(C.leaf, .2) : alpha(C.coral, .2), borderRadius: BorderRadius.circular(18)),
              alignment: Alignment.center,
              child: Ico(win ? 'trophy' : 'x', size: 28, color: win ? C.leaf : C.coral, stroke: 2.2),
            ),
            const SizedBox(height: 10),
            Text(win ? 'Kamu menang!' : 'Belum berhasil', style: display(26)),
            const SizedBox(height: 4),
            Text(ket, style: body(14, color: C.mute)),
            const SizedBox(height: 12),
            if (!app.masuk) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: const Color(0x40000000), borderRadius: BorderRadius.circular(999)),
                child: Text(koin > 0 ? '+$koin koin · tidak tersimpan' : 'Skor tidak tersimpan', style: body(14, w: FontWeight.w700, color: C.mute)),
              ),
              const SizedBox(height: 6),
              Text('Masuk supaya koin dan skormu tersimpan.', style: body(13, color: C.mute)),
            ] else if (koin > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: alpha(C.gold, .16), borderRadius: BorderRadius.circular(999)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [const GoldCoin(size: 20, spin: false), const SizedBox(width: 6), Text('+$koin koin', style: body(15, w: FontWeight.w800, color: C.goldLight))]),
              )
            else
              Text('Coba lagi, kamu pasti bisa.', style: body(13.5, color: C.mute)),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(child: LineButton('Kembali', onTap: () => Navigator.pop(ctx, false))),
              const SizedBox(width: 10),
              Expanded(child: GoldButton('Main lagi', height: 54, onTap: () => Navigator.pop(ctx, true))),
            ]),
            if (app.masuk) ...[
              const SizedBox(height: 8),
              Text('Energi tersisa ${app.energi}/5', style: body(12, color: C.mute)),
            ],
          ]),
        ),
        ),
      ),
    );
    if (!mounted) return;
    if (again == true && app.pakaiEnergi()) {
      setState(() {
        _over = false;
        _round++;
        _hud = '';
        _bar = 1;
      });
    } else {
      if (again == true) toast(context, 'Energi habis, tunggu sebentar ya');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final key = ValueKey('${widget.id}-$_round');
    final Widget game = switch (widget.id) {
      'gelembung' => _BubbleGame(key: key, hud: _setHud, end: _end),
      'pelet' => _PelletGame(key: key, hud: _setHud, end: _end),
      'sirip' => _FinQuiz(key: key, hud: _setHud, end: _end),
      'buru' => _LarvaGame(key: key, hud: _setHud, end: _end),
      _ => _ContestGame(key: key, hud: _setHud, end: _end),
    };
    final hint = switch (widget.id) {
      'gelembung' => 'Ketuk gelembung sebelum hilang. Gelembung emas bernilai 2.',
      'pelet' => 'Geser keranjang. Hindari kerikil abu-abu!',
      'sirip' => 'Tebak jenis cupang dari fotonya.',
      'buru' => 'Geser jari, cupang mengikuti. Hindari sampah dan bayangan predator.',
      _ => 'Ketuk "Kembangkan!" saat bulatan tepat di cincin.',
    };
    return SizedBox.expand(
      child: Scaffold(
        backgroundColor: const Color(0xFF203020),
        body: Stack(fit: StackFit.expand, children: [
          Positioned.fill(child: Image.asset('assets/img/tankbg.jpg', fit: BoxFit.cover)),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x8C28060A), Color(0x2628060A), Color(0x8C28060A)], stops: [0, .4, 1]),
              ),
            ),
          ),
          Positioned.fill(child: game),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
              child: Row(children: [
                RoundIconButton('x', 'Keluar', () => Navigator.of(context).maybePop()),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    decoration: BoxDecoration(color: const Color(0x991A0304), borderRadius: BorderRadius.circular(14), border: Border.all(color: alpha(C.gold, .35))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                      Text(g.nama, style: body(12.5, w: FontWeight.w700, color: const Color(0xFFF0D9C8))),
                      const SizedBox(height: 5),
                      Bar(_bar * 100, C.gold, height: 6),
                    ]),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  constraints: const BoxConstraints(minWidth: 64),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(gradient: goldGradient, borderRadius: BorderRadius.circular(14)),
                  child: Text(_hud, textAlign: TextAlign.center, style: body(15, w: FontWeight.w800, color: C.ink)),
                ),
              ]),
            ),
          ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 18 + MediaQuery.of(context).padding.bottom,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: const Color(0x9E1A0304), borderRadius: BorderRadius.circular(16), border: Border.all(color: alpha(C.gold, .3))),
                child: Text(hint, textAlign: TextAlign.center, style: body(13, color: const Color(0xFFF0D9C8))),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

typedef HudFn = void Function(String text, double bar);
typedef EndFn = Future<void> Function(bool win, int skor, String ket);

/// Dasar untuk permainan berbasis waktu.
abstract class _TickState<T extends StatefulWidget> extends State<T> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double t = 0;
  bool done = false;
  Size size = Size.zero;
  final r = Random();

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) {
      final dt = ((d - _last).inMicroseconds / 1e6).clamp(0, .05).toDouble();
      _last = d;
      if (done || size == Size.zero) return;
      t += dt;
      step(dt);
      if (mounted) setState(() {});
    })
      ..start();
  }

  void step(double dt);

  void finish() {
    done = true;
    _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

/// Cupang latar yang berenang pelan.
class _Swimmer {
  double x = 60, y = 260, tx = 200, ty = 300;
  bool right = true;
  void step(double dt, Size s, Random r) {
    final dx = tx - x, dy = ty - y, d = sqrt(dx * dx + dy * dy);
    if (d < 6) {
      tx = 10 + r.nextDouble() * max(1, s.width - 170);
      ty = 140 + r.nextDouble() * max(1, s.height - 360);
    } else {
      x += dx / d * 40 * dt;
      y += dy / d * 28 * dt;
      if (dx.abs() > 2) right = dx > 0;
    }
  }

  Widget build(Jenis j, {double w = 150}) => Positioned(left: x, top: y, child: IgnorePointer(child: Opacity(opacity: .9, child: FishImg(j, width: w, faceLeft: !right))));
}

class _Pop {
  double x, y, life;
  final String s;
  _Pop(this.x, this.y, this.s, [this.life = .7]);
}

Widget _popWidget(_Pop p) => Positioned(
      left: p.x - 30,
      top: p.y - 20 - (0.7 - p.life) * 50,
      width: 60,
      child: IgnorePointer(child: Opacity(opacity: (p.life / .7).clamp(0, 1).toDouble(), child: Text(p.s, textAlign: TextAlign.center, style: display(22, color: C.goldLight)))),
    );

// ---------------------------------------------------------------- 1. Pecah Gelembung

class _BubbleGame extends StatefulWidget {
  final HudFn hud;
  final EndFn end;
  const _BubbleGame({super.key, required this.hud, required this.end});
  @override
  State<_BubbleGame> createState() => _BubbleGameState();
}

class _Bub {
  double x, y, z, v, wob;
  final bool gold;
  _Bub(this.x, this.y, this.z, this.v, this.wob, this.gold);
}

class _BubbleGameState extends _TickState<_BubbleGame> {
  static const dur = 20.0, target = 12;
  final _bubs = <_Bub>[], _pops = <_Pop>[];
  final _sw = _Swimmer();
  final _j = _myJenis();
  int n = 0;
  double spawn = 0;

  @override
  void step(double dt) {
    _sw.step(dt, size, r);
    spawn -= dt;
    if (spawn <= 0) {
      spawn = .55 + r.nextDouble() * .4;
      final z = 44 + r.nextDouble() * 46;
      _bubs.add(_Bub(20 + r.nextDouble() * (size.width - z - 40), size.height - 120, z, 60 + r.nextDouble() * 50, r.nextDouble() * 6, r.nextDouble() < .15));
    }
    for (final b in _bubs) {
      b.y -= b.v * dt;
    }
    _bubs.removeWhere((b) => b.y < 90);
    for (final p in _pops) {
      p.life -= dt;
    }
    _pops.removeWhere((p) => p.life <= 0);
    widget.hud('$n/$target', max(0, 1 - t / dur));
    if (n >= target) {
      finish();
      widget.end(true, n, '$n gelembung dipecahkan');
    } else if (t >= dur) {
      finish();
      widget.end(false, n, '$n dari $target gelembung');
    }
  }

  void _tap(_Bub b) {
    if (done) return;
    _bubs.remove(b);
    n += b.gold ? 2 : 1;
    _pops.add(_Pop(b.x + b.z / 2, b.y, b.gold ? '+2' : '+1'));
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, c) {
        size = Size(c.maxWidth, c.maxHeight);
        return Stack(children: [
          _sw.build(_j),
          for (final b in _bubs)
            Positioned(
              left: b.x + sin(t * 2 + b.wob) * 6,
              top: b.y,
              child: GestureDetector(behavior: HitTestBehavior.opaque, onTapDown: (_) => _tap(b), child: BubbleDot(size: b.z, gold: b.gold)),
            ),
          for (final p in _pops) _popWidget(p),
        ]);
      });
}

// ---------------------------------------------------------------- 2. Tangkap Pelet

class _PelletGame extends StatefulWidget {
  final HudFn hud;
  final EndFn end;
  const _PelletGame({super.key, required this.hud, required this.end});
  @override
  State<_PelletGame> createState() => _PelletGameState();
}

class _Drop {
  double x, y, v;
  final bool bad;
  bool gone = false;
  _Drop(this.x, this.y, this.v, this.bad);
}

class _PelletGameState extends _TickState<_PelletGame> {
  static const dur = 45.0, target = 10;
  final _items = <_Drop>[], _pops = <_Pop>[];
  final _sw = _Swimmer();
  final _j = _myJenis();
  double bx = -1, spawn = 0;
  int n = 0, miss = 0;

  @override
  void step(double dt) {
    if (bx < 0) bx = size.width / 2;
    _sw.step(dt, size, r);
    spawn -= dt;
    if (spawn <= 0) {
      spawn = max(.45, .8 + r.nextDouble() * .5 - min(.4, t * .01));
      _items.add(_Drop(20 + r.nextDouble() * (size.width - 40), 110, 120 + r.nextDouble() * 60 + t * 3, r.nextDouble() < .22));
    }
    final by = size.height - 150;
    for (final p in _items) {
      p.y += p.v * dt;
      if (!p.gone && p.y > by - 6 && p.y < by + 22 && (p.x - bx).abs() < 50) {
        p.gone = true;
        if (p.bad) {
          miss++;
          _pops.add(_Pop(p.x, by, 'Aduh!'));
          HapticFeedback.heavyImpact();
        } else {
          n++;
          _pops.add(_Pop(p.x, by, '+1'));
        }
      }
      if (!p.gone && p.y > size.height) {
        p.gone = true;
        if (!p.bad) miss++;
      }
    }
    _items.removeWhere((p) => p.gone);
    for (final p in _pops) {
      p.life -= dt;
    }
    _pops.removeWhere((p) => p.life <= 0);
    widget.hud('$n/$target · ${'♥' * max(0, 3 - miss)}', max(0, 1 - t / dur));
    if (n >= target) {
      finish();
      widget.end(true, n, '$n pelet tertangkap');
    } else if (miss >= 3 || t >= dur) {
      finish();
      widget.end(false, n, '$n pelet tertangkap');
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, c) {
        size = Size(c.maxWidth, c.maxHeight);
        final by = size.height - 150;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: (d) => bx = d.localPosition.dx.clamp(48, size.width - 48).toDouble(),
          onPanUpdate: (d) => bx = d.localPosition.dx.clamp(48, size.width - 48).toDouble(),
          child: Stack(children: [
            _sw.build(_j),
            for (final p in _items)
              Positioned(
                left: p.x - 7,
                top: p.y - 7,
                child: Container(
                  width: p.bad ? 16 : 14,
                  height: p.bad ? 14 : 14,
                  decoration: BoxDecoration(
                    shape: p.bad ? BoxShape.rectangle : BoxShape.circle,
                    borderRadius: p.bad ? BorderRadius.circular(4) : null,
                    color: p.bad ? const Color(0xFF8F8A84) : const Color(0xFFC8792E),
                    boxShadow: [BoxShadow(color: p.bad ? const Color(0xFF55504A) : const Color(0xFF7A3E12), offset: const Offset(-2, -2))],
                  ),
                ),
              ),
            Positioned(left: (bx < 0 ? size.width / 2 : bx) - 48, top: by - 10, child: const IgnorePointer(child: ProdArt('pelet', size: 96))),
            for (final p in _pops) _popWidget(p),
          ]),
        );
      });
}

// ---------------------------------------------------------------- 3. Tebak Sirip

class _FinQuiz extends StatefulWidget {
  final HudFn hud;
  final EndFn end;
  const _FinQuiz({super.key, required this.hud, required this.end});
  @override
  State<_FinQuiz> createState() => _FinQuizState();
}

class _FinQuizState extends State<_FinQuiz> {
  static const total = 5;
  final r = Random();
  late final List<Jenis> soal = (List.of(jenisList)..shuffle(r)).take(total).toList();
  int q = 0, benar = 0;
  String? pilih;
  late List<Jenis> opsi = _buatOpsi();

  List<Jenis> _buatOpsi() {
    final a = soal[q];
    final lain = (jenisList.where((j) => j.id != a.id).toList()..shuffle(r)).take(3);
    return [a, ...lain]..shuffle(r);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.hud('0/$total', 1));
  }

  void _jawab(Jenis j) {
    if (pilih != null) return;
    final ok = j.id == soal[q].id;
    setState(() {
      pilih = j.id;
      if (ok) benar++;
    });
    HapticFeedback.selectionClick();
    widget.hud('$benar/$total', 1 - (q + 1) / total);
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      if (q + 1 >= total) {
        widget.end(benar >= 4, benar, '$benar dari $total jawaban benar');
        return;
      }
      setState(() {
        q++;
        pilih = null;
        opsi = _buatOpsi();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = soal[q];
    return SafeArea(
      child: Bound(
        max: 520,
        child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 80, 18, 90),
        child: Column(children: [
          Text('Soal ${q + 1} dari $total', style: body(13.5, w: FontWeight.w700, color: C.goldLight)),
          const SizedBox(height: 6),
          Text('Cupang jenis apa ini?', style: display(26)),
          const SizedBox(height: 14),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: WarmStage(child: Padding(padding: const EdgeInsets.all(24), child: FishImg(a))),
            ),
          ),
          const SizedBox(height: 14),
          for (final o in opsi)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Pressable(
                onTap: () => _jawab(o),
                child: Container(
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: pilih == null
                        ? const Color(0xB31A0304)
                        : o.id == a.id
                            ? const Color(0xFF4E7A2A)
                            : o.id == pilih
                                ? C.red
                                : const Color(0x801A0304),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: alpha(C.gold, .4)),
                  ),
                  child: Text(o.nama, style: body(15, w: FontWeight.w700, color: C.white)),
                ),
              ),
            ),
        ]),
      ),
      ),
    );
  }
}

// ---------------------------------------------------------------- 4. Buru Jentik

class _LarvaGame extends StatefulWidget {
  final HudFn hud;
  final EndFn end;
  const _LarvaGame({super.key, required this.hud, required this.end});
  @override
  State<_LarvaGame> createState() => _LarvaGameState();
}

class _Thing {
  double x, y, vx;
  final String k;
  bool hit = false;
  _Thing(this.x, this.y, this.vx, this.k);
}

class _LarvaGameState extends _TickState<_LarvaGame> {
  final _items = <_Thing>[], _pops = <_Pop>[];
  final _j = _myJenis();
  final _pred = jenisById('pksamurai');
  double x = -1, y = 0, tx = 0, ty = 0, spawn = 0, speed = 90, inv = 0;
  bool right = true;
  int score = 0, combo = 0, lives = 3;

  @override
  void step(double dt) {
    if (x < 0) {
      x = tx = size.width / 2;
      y = ty = size.height - 220;
    }
    speed = 90 + t * 4;
    spawn -= dt;
    inv = max(0, inv - dt);
    if (spawn <= 0) {
      spawn = max(.3, .9 - t * .01);
      final v = r.nextDouble();
      _items.add(_Thing(20 + r.nextDouble() * (size.width - 40), 90, (r.nextDouble() - .5) * 30, v < .72 ? 'jentik' : v < .9 ? 'sampah' : 'predator'));
    }
    final dx = tx - x, dy = ty - y;
    x += dx * min(1, dt * 6);
    y += dy * min(1, dt * 6);
    if (dx.abs() > 2) right = dx > 0;
    final mouth = Offset(x + (right ? 42 : -42), y);
    for (final it in _items) {
      it.y += (it.k == 'predator' ? speed * .8 : speed) * dt;
      it.x += it.vx * dt;
      if (it.k == 'predator') it.x += (x - it.x) * dt * .4;
      if (!it.hit && (Offset(it.x, it.y) - mouth).distance < (it.k == 'predator' ? 45 : 30)) {
        it.hit = true;
        if (it.k == 'jentik') {
          combo++;
          final int p = 10 + min<int>(40, combo * 2);
          score += p;
          _pops.add(_Pop(it.x, it.y, '+$p'));
        } else if (inv == 0) {
          lives--;
          combo = 0;
          inv = 1.2;
          HapticFeedback.heavyImpact();
          _pops.add(_Pop(it.x, it.y, it.k == 'predator' ? 'Aduh!' : 'Sampah!', .8));
        }
      }
      if (it.k == 'jentik' && !it.hit && it.y > size.height - 40) {
        it.hit = true;
        combo = 0;
      }
    }
    _items.removeWhere((i) => i.hit || i.y > size.height + 80);
    for (final p in _pops) {
      p.life -= dt;
    }
    _pops.removeWhere((p) => p.life <= 0);
    widget.hud('${fmt(score)} · ${'♥' * max(0, lives)}', lives / 3);
    if (lives <= 0) {
      finish();
      widget.end(score >= 300, score, 'Skor ${fmt(score)}');
    }
  }

  void _move(Offset p) {
    tx = p.dx;
    ty = max(110, p.dy);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, c) {
        size = Size(c.maxWidth, c.maxHeight);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: (d) => _move(d.localPosition),
          onPanUpdate: (d) => _move(d.localPosition),
          child: Stack(children: [
            for (final it in _items)
              if (it.k == 'predator')
                Positioned(
                  left: it.x - 75,
                  top: it.y - 55,
                  child: Opacity(opacity: .75, child: FishImg(_pred, width: 150, faceLeft: x < it.x, filter: const ColorFilter.matrix([.15, 0, 0, 0, 0, 0, .12, 0, 0, 0, 0, 0, .12, 0, 0, 0, 0, 0, 1, 0]))),
                )
              else if (it.k == 'sampah')
                Positioned(left: it.x - 16, top: it.y - 14, child: const ProdArt('kondisioner', size: 34))
              else
                Positioned(left: it.x - 14, top: it.y - 16, child: Transform.rotate(angle: sin(t * 8 + it.x) * .3, child: const ProdArt('jentik', size: 32))),
            if (x >= 0)
              Positioned(
                left: x - 60,
                top: y - 45,
                child: Opacity(opacity: inv > 0 && (inv * 10).floor().isOdd ? .4 : 1, child: FishImg(_j, width: 120, faceLeft: !right)),
              ),
            for (final p in _pops) _popWidget(p),
          ]),
        );
      });
}

// ---------------------------------------------------------------- 5. Kontes Cupang

class _ContestGame extends StatefulWidget {
  final HudFn hud;
  final EndFn end;
  const _ContestGame({super.key, required this.hud, required this.end});
  @override
  State<_ContestGame> createState() => _ContestGameState();
}

class _Note {
  final double t;
  bool done = false;
  _Note(this.t);
}

class _ContestGameState extends _TickState<_ContestGame> {
  static const beat = .6, ringX = 70.0, speed = 180.0;
  final _j = _myJenis();
  late final List<_Note> notes;
  late final double endT;
  late final int bonus;
  int score = 0, combo = 0;
  String judge = '';
  Color judgeC = C.white;
  double judgeT = 0, flare = 0;

  @override
  void initState() {
    super.initState();
    final rr = Random();
    final list = <_Note>[];
    for (var i = 0; i < 40; i++) {
      if (rr.nextDouble() < .8 || i.isEven) list.add(_Note(2 + i * beat));
    }
    notes = list;
    endT = list.last.t + 2;
    final f = app.ikan.firstWhere((x) => x.dewasa, orElse: () => app.ikan.isNotEmpty ? app.ikan.first : Ikan(id: 0, nama: '', jenis: 'koi', kelamin: 'jantan'));
    bonus = (((f.kesehatan + f.mood) / 200) * 20).round();
  }

  @override
  void step(double dt) {
    judgeT = max(0, judgeT - dt);
    flare = max(0, flare - dt);
    for (final n in notes) {
      if (!n.done && t - n.t > .22) {
        n.done = true;
        combo = 0;
        _judge('MELESET', C.coral);
      }
    }
    widget.hud(fmt(score), max(0, 1 - t / endT));
    if (t > endT) {
      finish();
      final sc = (score * (1 + bonus / 100)).round();
      widget.end(sc >= 5000, sc, 'Skor ${fmt(sc)} (bonus sehat +$bonus%)');
    }
  }

  void _judge(String s, Color c) {
    judge = s;
    judgeC = c;
    judgeT = .6;
  }

  void _tap() {
    if (done) return;
    flare = .5;
    HapticFeedback.lightImpact();
    _Note? n;
    for (final x in notes) {
      if (!x.done && (x.t - t).abs() < .22) {
        n = x;
        break;
      }
    }
    if (n == null) return;
    final e = (n.t - t).abs();
    n.done = true;
    combo++;
    final (lab, pts, col) = e < .06 ? ('SEMPURNA!', 300, C.goldLight) : e < .12 ? ('BAGUS', 180, C.cream) : ('OKE', 80, C.leaf);
    score += pts + combo * 5;
    _judge(lab, col);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, c) {
        size = Size(c.maxWidth, c.maxHeight);
        final laneY = c.maxHeight * .62;
        return Stack(children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: c.maxHeight * .3,
            child: ClipPath(
              clipper: _SpotClip(),
              child: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x73FFDC96), Color(0x00FFDC96)]))),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: c.maxHeight * .2,
            child: Center(child: Transform.scale(scale: 1 + .15 * sin(flare / .5 * pi), child: FishImg(_j, width: 210))),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: laneY - 30,
            height: 60,
            child: Container(color: const Color(0x8C1A0304)),
          ),
          Positioned(
            left: ringX - 26,
            top: laneY - 26,
            child: Container(width: 52, height: 52, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.gold, width: 3), boxShadow: const [BoxShadow(color: Color(0x80F2B640), blurRadius: 14)])),
          ),
          for (final n in notes)
            if (!n.done && ringX + (n.t - t) * speed < c.maxWidth + 40)
              Positioned(
                left: ringX + (n.t - t) * speed - 18,
                top: laneY - 18,
                child: Container(width: 36, height: 36, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0xFFFFF1BF), C.goldDeep]))),
              ),
          if (judgeT > 0)
            Positioned(left: 0, right: 0, top: laneY - 80, child: Center(child: Opacity(opacity: (judgeT / .6).clamp(0, 1).toDouble(), child: Text(judge, style: display(28, color: judgeC))))),
          if (combo >= 3) Positioned(right: 18, top: laneY + 40, child: Text('$combo combo', style: body(15, w: FontWeight.w800, color: C.goldLight))),
          Positioned(
            left: 24,
            right: 24,
            bottom: 90 + MediaQuery.of(context).padding.bottom,
            child: GoldButton('Kembangkan!', height: 64, onTap: _tap),
          ),
        ]);
      });
}

class _SpotClip extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(s.width * .44, 0)
    ..lineTo(s.width * .56, 0)
    ..lineTo(s.width * .9, s.height)
    ..lineTo(s.width * .1, s.height)
    ..close();
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
