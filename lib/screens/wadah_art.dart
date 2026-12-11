import 'dart:math';

import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

/// Animasi zoom antar ukuran wadah (rak ↔ halaman wadah) tanpa gambar terpotong.
Widget heroWadah(BuildContext flightContext, Animation<double> animation, HeroFlightDirection direction, BuildContext fromContext, BuildContext toContext) {
  final to = toContext.widget as Hero;
  return FittedBox(fit: BoxFit.contain, child: to.child);
}

/// Rasio tinggi:lebar gambar wadah.
double rasioWadah(int level) => level < 2 ? 1.18 : (level == 4 ? .86 : .76);

/// Gambar wadah (toples sampai aquascape bermesin) berisi foto cupang.
/// Dipakai kecil di rak dan besar di halaman wadah.
class WadahArt extends StatefulWidget {
  final int level;
  final Jenis? jenis;
  final double width;
  final bool hidup;
  final bool sakit;
  final double air;
  final Widget? isi; // kalau diisi, menggantikan ikan bergoyang
  final int makanTick; // berubah = jalankan animasi pelet jatuh & ikan naik
  final int kembangTick; // berubah = ikan mengembangkan sirip
  final int segarTick; // berubah = air disegarkan
  const WadahArt({
    super.key,
    required this.level,
    this.jenis,
    required this.width,
    this.hidup = true,
    this.sakit = false,
    this.air = 90,
    this.isi,
    this.makanTick = 0,
    this.kembangTick = 0,
    this.segarTick = 0,
  });
  @override
  State<WadahArt> createState() => _WadahArtState();
}

class _WadahArtState extends State<WadahArt> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: 3600 + Random().nextInt(1200)));
  late final AnimationController _feed = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  late final AnimationController _flare = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final AnimationController _fresh = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void initState() {
    super.initState();
    if (widget.hidup) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant WadahArt old) {
    super.didUpdateWidget(old);
    if (widget.hidup && !_c.isAnimating) _c.repeat();
    if (!widget.hidup && _c.isAnimating) _c.stop();
    if (widget.makanTick != old.makanTick) _feed.forward(from: 0);
    if (widget.kembangTick != old.kembangTick) _flare.forward(from: 0);
    if (widget.segarTick != old.segarTick) _fresh.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    _feed.dispose();
    _flare.dispose();
    _fresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.width;
    final lv = widget.level.clamp(0, 4).toInt();
    final h = w * rasioWadah(lv);
    final kotor = ((100 - widget.air) / 100).clamp(0, 1).toDouble();
    return RepaintBoundary(
      child: SizedBox(
      width: w,
      height: h,
      child: AnimatedBuilder(
        animation: Listenable.merge([_c, _feed, _flare, _fresh]),
        builder: (_, __) {
          final t = _c.value * 2 * pi;
          return lv < 2 ? _toples(w, h, lv, t, kotor) : _akuarium(w, h, lv, t, kotor);
        },
      ),
    ),
    );
  }

  /// Seberapa jauh ikan naik ke permukaan saat diberi makan (0..1).
  double get _naik {
    final v = _feed.value;
    if (!_feed.isAnimating && v == 0) return 0;
    return v < .25 ? Curves.easeOut.transform(v / .25) : v > .8 ? 1 - Curves.easeIn.transform((v - .8) / .2) : 1;
  }

  Widget _ikan(double fw, double t, {double lift = 0}) {
    if (widget.jenis == null) return const SizedBox.shrink();
    final n = _naik;
    final sx = sin(t) * fw * .14 * (1 - n);
    final right = n > 0 ? true : cos(t) >= 0;
    final flare = _flare.isAnimating ? sin(_flare.value * pi) : 0.0;
    return Transform.translate(
      offset: Offset(sx, sin(t * 2) * 3 + (widget.sakit ? fw * .22 : 0) - lift * n),
      child: Transform.rotate(
        angle: widget.sakit ? .22 : sin(t * 1.7) * .05 - n * .12,
        child: Transform.scale(scale: 1 + flare * .16, child: FishImg(
          widget.jenis!,
          width: fw,
          faceLeft: !right,
          filter: widget.sakit ? const ColorFilter.matrix([.6, .3, .1, 0, 0, .2, .65, .1, 0, 0, .2, .3, .45, 0, 0, 0, 0, 0, 1, 0]) : null,
        )),
      ),
    );
  }

  /// Pelet yang jatuh dari permukaan saat diberi makan.
  Widget _pelet(double w, double top, double range) {
    final v = _feed.value;
    if (v == 0 || v >= 1) return const SizedBox.shrink();
    final s = max(3.0, w * .025);
    return Stack(children: [
      for (var i = 0; i < 5; i++)
        Builder(builder: (_) {
          final start = i * .06;
          final p = ((v - start) / .5).clamp(0, 1).toDouble();
          final gone = v > .45 + i * .07;
          if (p == 0 || gone) return const SizedBox.shrink();
          return Positioned(
            left: w * (.36 + i * .07) + sin(p * 6 + i) * 2,
            top: top + p * range,
            child: Container(width: s, height: s, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFC8792E), boxShadow: [BoxShadow(color: Color(0xFF7A3E12), offset: Offset(-1, -1))])),
          );
        }),
    ]);
  }

  /// Kilau putih saat air disegarkan.
  Widget _kilau() => _fresh.isAnimating ? IgnorePointer(child: Container(color: Color.fromRGBO(255, 250, 235, .35 * (1 - _fresh.value)))) : const SizedBox.shrink();

  Widget _gelembung(double w, double h, double t, double top, int n) => Stack(children: [
        for (var i = 0; i < n; i++)
          Builder(builder: (_) {
            final p = ((t / (2 * pi)) * (1 + i * .3) + i * .37) % 1.0;
            final s = 3.0 + (i % 3) * 2;
            return Positioned(
              left: w * (.25 + (i * .19) % .5) + sin(p * 8 + i) * 3,
              top: top + (h - top) * (1 - p) - 8,
              child: Opacity(
                opacity: (p < .15 ? p / .15 : 1 - p).clamp(0, 1).toDouble(),
                child: Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xCCFFF5E1), width: 1))),
              ),
            );
          }),
      ]);

  Widget _toples(double w, double h, int lv, double t, double kotor) {
    final waterTop = h * .2;
    final air = Color.lerp(const Color(0x66BFE3CF), const Color(0x99A0743A), kotor)!;
    final air2 = Color.lerp(const Color(0x995E9A77), const Color(0xCC6E4A1E), kotor)!;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(
        left: w * .08,
        right: w * .08,
        bottom: -h * .03,
        height: h * .08,
        child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 14)])),
      ),
      Positioned.fill(
        child: ClipPath(
          clipper: JarClipper(),
          child: Stack(children: [
            Positioned.fill(child: Container(color: const Color(0x1FFFF5E1))),
            Positioned(
              left: 0,
              right: 0,
              top: waterTop,
              bottom: 0,
              child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [air, air2]))),
            ),
            Positioned(left: 0, right: 0, top: waterTop, height: 2, child: Container(color: const Color(0x99FFFAEB))),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: h * .1,
              child: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFD8C39A), Color(0xFFA88A5E)]))),
            ),
            Positioned.fill(child: _gelembung(w, h, t, waterTop, 3)),
            Positioned.fill(child: _pelet(w, waterTop, h * .18)),
            Positioned(
              left: 0,
              right: 0,
              top: waterTop + h * .12,
              child: Center(child: widget.isi ?? _ikan(w * .62, t, lift: h * .1)),
            ),
            Positioned.fill(child: _kilau()),
          ]),
        ),
      ),
      Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _JarGlass(lv)))),
    ]);
  }

  Widget _akuarium(double w, double h, int lv, double t, double kotor) {
    final hood = lv == 4 ? h * .1 : 0.0;
    final stand = h * .09;
    final top = hood + h * .03;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(
        left: w * .04,
        right: w * .04,
        bottom: -h * .02,
        height: h * .06,
        child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 16)])),
      ),
      // kaki/tatakan
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        height: stand,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: lv >= 3 ? const [Color(0xFF3A2E2A), Color(0xFF1A1412)] : const [Color(0xFF8A5A2B), Color(0xFF5E3A18)]),
          ),
        ),
      ),
      // kaca berisi air
      Positioned(
        left: w * .02,
        right: w * .02,
        top: top,
        bottom: stand - 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/img/tankbg.jpg', fit: BoxFit.cover),
            Container(color: Color.lerp(const Color(0x00000000), const Color(0x8C7A5520), kotor)),
            if (lv == 4)
              const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x66FFE6A0), Color(0x00FFE6A0)], stops: [0, .6]))),
            Positioned(left: 0, right: 0, top: h * .04, height: 1.5, child: Container(color: const Color(0x99FFFAEB))),
            _gelembung(w, h - stand - top, t, h * .05, lv >= 3 ? 7 : 4),
            if (lv >= 3)
              Positioned(
                right: w * .05,
                top: 0,
                width: w * .1,
                height: (h - stand - top) * .5,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
                    gradient: const LinearGradient(colors: [Color(0xFF4A4A48), Color(0xFF2A2A28)]),
                    border: Border.all(color: const Color(0x33FFFFFF)),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    for (var i = 0; i < 3; i++) Container(height: 1.5, margin: const EdgeInsets.fromLTRB(3, 0, 3, 3), color: const Color(0x55FFFFFF)),
                  ]),
                ),
              ),
            if (lv == 4)
              Positioned(
                left: w * .04,
                top: h * .08,
                width: w * .025,
                height: (h - stand - top) * .55,
                child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFE8E2D8), Color(0xFFC0392B)]))),
              ),
            _pelet(w * .96, h * .04, (h - stand - top) * .3),
            Positioned(
              left: 0,
              right: 0,
              top: (h - stand - top) * .28,
              child: Center(child: widget.isi ?? _ikan(w * .4, t, lift: (h - stand - top) * .18)),
            ),
            _kilau(),
            const DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment(-.3, -.2), colors: [Color(0x26FFFFFF), Color(0x00FFFFFF)])),
            ),
          ]),
        ),
      ),
      // bingkai kaca
      Positioned(
        left: w * .02,
        right: w * .02,
        top: top,
        bottom: stand - 1,
        child: IgnorePointer(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: lv >= 3 ? const Color(0xFF1E1E1C) : const Color(0xCCE8F0EC), width: lv >= 3 ? 3 : 1.6),
            ),
          ),
        ),
      ),
      // tutup lampu (aquascape bermesin)
      if (lv == 4)
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: hood + h * .035,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2A2A28), Color(0xFF121210)]),
              boxShadow: [BoxShadow(color: alpha(const Color(0xFFFFD68A), .35 + .1 * sin(t)), blurRadius: 18, offset: const Offset(0, 8))],
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(height: 3, margin: EdgeInsets.symmetric(horizontal: w * .08), decoration: BoxDecoration(color: const Color(0xFFFFF1C9), borderRadius: BorderRadius.circular(3))),
            ),
          ),
        ),
    ]);
  }
}

/// Bentuk toples kaca bermulut lebar.
class JarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => jarPath(s);
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

Path jarPath(Size s) {
  final w = s.width, h = s.height;
  return Path()
    ..moveTo(w * .2, h * .03)
    ..lineTo(w * .8, h * .03)
    ..lineTo(w * .8, h * .1)
    ..cubicTo(w * .96, h * .14, w * .98, h * .22, w * .98, h * .3)
    ..lineTo(w * .98, h * .86)
    ..quadraticBezierTo(w * .98, h, w * .84, h)
    ..lineTo(w * .16, h)
    ..quadraticBezierTo(w * .02, h, w * .02, h * .86)
    ..lineTo(w * .02, h * .3)
    ..cubicTo(w * .02, h * .22, w * .04, h * .14, w * .2, h * .1)
    ..close();
}

class _JarGlass extends CustomPainter {
  final int level;
  _JarGlass(this.level);
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawPath(jarPath(s), Paint()..style = PaintingStyle.stroke..strokeWidth = max(1.2, w * .012)..color = const Color(0xB3FFF5E1));
    final hl = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * .12, h * .34), Offset(w * .12, h * .78), hl..strokeWidth = w * .045..color = const Color(0x66FFFFFF));
    canvas.drawLine(Offset(w * .88, h * .4), Offset(w * .88, h * .52), hl..strokeWidth = w * .025..color = const Color(0x40FFFFFF));
    // bibir toples
    final rim = RRect.fromRectAndRadius(Rect.fromLTWH(w * .17, 0, w * .66, h * .06), Radius.circular(h * .03));
    canvas.drawRRect(rim, Paint()..color = level == 1 ? C.gold : const Color(0xCCFFF5E1));
    if (level == 1) canvas.drawRRect(rim, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = const Color(0xFF9A6A1A));
  }

  @override
  bool shouldRepaint(_JarGlass old) => old.level != level;
}

/// Papan meja kayu.
class MejaPapan extends StatelessWidget {
  final double height;
  const MejaPapan({super.key, this.height = 22});
  @override
  Widget build(BuildContext context) => Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFC08A4E), Color(0xFF8A5A2B), Color(0xFF5E3A18)], stops: [0, .35, 1]),
          boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 18, offset: Offset(0, 12))],
        ),
        child: Align(alignment: Alignment.topCenter, child: Container(height: height * .22, decoration: BoxDecoration(color: const Color(0x33FFE6B4), borderRadius: BorderRadius.circular(6)))),
      );
}
