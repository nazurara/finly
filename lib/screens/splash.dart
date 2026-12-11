import 'dart:math';

import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart' show Shell;
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'intro.dart';
import 'login.dart';

/// Pindah halaman dengan memudar + sedikit membesar.
Route<T> fadeRoute<T>(Widget page, {int ms = 650}) => PageRouteBuilder<T>(
      transitionDuration: Duration(milliseconds: ms),
      reverseTransitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) {
        final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(opacity: c, child: ScaleTransition(scale: Tween(begin: 1.04, end: 1.0).animate(c), child: child));
      },
    );

/// Halaman tujuan setelah layar pembuka, sesuai status pemain.
Widget halamanAwal() {
  if (!app.introDone) return const IntroScreen();
  if (!app.sudahPilihAkun) return const LoginScreen();
  return const Shell();
}

/// Layar pembuka beranimasi: gelembung, sinar cahaya, logo muncul, lalu cupang berenang di bilah muat.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  @override
  void initState() {
    super.initState();
    _intro.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        navKey.currentState?.pushReplacement(fadeRoute(halamanAwal(), ms: 800));
      }
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoW = min(size.width * .78, 460.0);
    return Scaffold(
      backgroundColor: C.bgDeep,
      body: AnimatedBuilder(
        animation: Listenable.merge([_intro, _loop]),
        builder: (context, _) {
          final t = _intro.value;
          double seg(double a, double b, [Curve c = Curves.easeOutCubic]) => c.transform(((t - a) / (b - a)).clamp(0, 1).toDouble());
          final logoIn = seg(.05, .45, Curves.elasticOut);
          final logoFade = seg(.05, .25);
          final shine = seg(.45, .8, Curves.easeInOut);
          final text = seg(.5, .75);
          final bar = seg(.3, 1, Curves.easeInOut);
          return Stack(fit: StackFit.expand, children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(center: Alignment(0, -.2), radius: 1.1, colors: [Color(0xFFA3262A), C.bgMid, C.bgDeep], stops: [0, .52, 1]),
              ),
            ),
            // sinar cahaya berputar pelan di belakang logo
            Center(
              child: Opacity(
                opacity: .55 * seg(0, .4),
                child: Transform.rotate(
                  angle: _loop.value * 2 * pi,
                  child: CustomPaint(size: Size.square(max(size.width, size.height) * 1.2), painter: _RaysPainter()),
                ),
              ),
            ),
            CustomPaint(painter: _BubblePainter(_loop.value)),
            Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Opacity(
                  opacity: logoFade,
                  child: Transform.scale(
                    scale: .55 + .45 * logoIn,
                    child: Transform.translate(
                      offset: Offset(0, sin(_loop.value * 2 * pi) * 6),
                      child: ShaderMask(
                        blendMode: BlendMode.srcATop,
                        shaderCallback: (r) => LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: const [Color(0x00FFFFFF), Color(0x66FFF6DC), Color(0x00FFFFFF)],
                          stops: [(shine * 1.4 - .4).clamp(0, 1).toDouble(), (shine * 1.4 - .25).clamp(0, 1).toDouble(), (shine * 1.4 - .1).clamp(0, 1).toDouble()],
                        ).createShader(r),
                        child: Image.asset('assets/img/logo.webp', width: logoW, filterQuality: FilterQuality.medium),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Opacity(
                  opacity: text,
                  child: Transform.translate(
                    offset: Offset(0, (1 - text) * 14),
                    child: Text('Kenal & rawat cupangmu', style: body(17, w: FontWeight.w700, color: C.paper2)),
                  ),
                ),
                const SizedBox(height: 34),
                SizedBox(
                  width: min(size.width * .62, 280.0),
                  height: 46,
                  child: LayoutBuilder(builder: (_, c) {
                    final w = c.maxWidth;
                    return Stack(clipBehavior: Clip.none, children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 4,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Container(
                            height: 7,
                            color: const Color(0x59000000),
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(widthFactor: bar, child: Container(decoration: const BoxDecoration(gradient: goldGradient))),
                          ),
                        ),
                      ),
                      Positioned(
                        left: bar * w - 30,
                        bottom: 10,
                        child: Opacity(opacity: seg(.3, .4), child: FishImg(jenisById('hmgold'), width: 46)),
                      ),
                    ]);
                  }),
                ),
              ]),
            ),
          ]);
        },
      ),
    );
  }
}

class _RaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2;
    final p = Paint()
      ..shader = RadialGradient(colors: const [Color(0x40FFD08A), Color(0x00FFD08A)]).createShader(Rect.fromCircle(center: c, radius: r));
    for (var i = 0; i < 12; i++) {
      final a = i / 12 * 2 * pi;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + cos(a - .09) * r, c.dy + sin(a - .09) * r)
        ..lineTo(c.dx + cos(a + .09) * r, c.dy + sin(a + .09) * r)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BubblePainter extends CustomPainter {
  final double t;
  _BubblePainter(this.t);
  static final _seeds = List.generate(18, (i) => (Random(i * 31 + 7).nextDouble(), Random(i * 17 + 3).nextDouble(), 4.0 + Random(i).nextDouble() * 12));
  @override
  void paint(Canvas canvas, Size s) {
    for (final (x, off, r) in _seeds) {
      final p = (t * (1 + r / 20) + off) % 1.0;
      final o = (p < .12 ? p / .12 : 1 - p).clamp(0, 1).toDouble();
      final pos = Offset(x * s.width + sin(p * 9 + off * 6) * 10, s.height * (1.05 - p * 1.1));
      canvas.drawCircle(pos, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = alpha(const Color(0xFFFFF0D2), .55 * o));
      canvas.drawCircle(pos.translate(-r * .35, -r * .35), r * .22, Paint()..color = alpha(Colors.white, .5 * o));
    }
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.t != t;
}
