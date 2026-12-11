import 'package:flutter/material.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Lampion harian: hadiah koin untuk mampir setiap hari, 7 hari berturut-turut.
Future<void> showCheckIn(BuildContext context) => showSheet(context, (ctx) => const _CheckIn());

class _CheckIn extends StatefulWidget {
  const _CheckIn();
  @override
  State<_CheckIn> createState() => _CheckInState();
}

class _CheckInState extends State<_CheckIn> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final hari = app.streak < 1 ? 1 : (app.streak > 7 ? 7 : app.streak);
    final bonus = bonusLogin[hari - 1];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Ico('flame', size: 15, color: C.gold),
        const SizedBox(width: 6),
        Text('$hari hari berturut-turut', style: body(13.5, w: FontWeight.w800, color: C.gold)),
      ]),
      const SizedBox(height: 8),
      Text(_done ? 'Lampion menyala!' : 'Nyalakan lampion\nhari ini', textAlign: TextAlign.center, style: display(30)),
      const SizedBox(height: 6),
      Text('Mampir tiap hari untuk koin. Lampion ketujuh berisi 50 koin.', textAlign: TextAlign.center, style: body(14, color: C.mute, height: 1.4)),
      SizedBox(height: 236, child: _LanternRope(hari: hari, claimed: _done || app.loginKlaim)),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          const IconBox('bowl', size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Bonus hari ke-$hari: $bonus koin', style: body(14, w: FontWeight.w700, color: C.white)),
              Text(hari < 7 ? 'Tinggal ${7 - hari} hari lagi menuju lampion 50 koin.' : 'Ini lampion terbesar, selamat!', style: body(13, color: C.mute)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      _done
          ? GoldButton('Tutup', height: 54, onTap: () => Navigator.pop(context))
          : GoldButton('Nyalakan & ambil $bonus koin', height: 54, onTap: () {
              final k = app.klaimLogin();
              setState(() => _done = true);
              if (k > 0) toast(context, '+$k koin');
            }),
      const SizedBox(height: 12),
      Text('Kalau terlewat sehari, hitungan kembali ke hari 1.', textAlign: TextAlign.center, style: body(12.5, color: C.mute)),
    ]);
  }
}

class _LanternRope extends StatelessWidget {
  final int hari;
  final bool claimed;
  const _LanternRope({required this.hari, required this.claimed});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, c) {
      final w = c.maxWidth;
      double ropeY(double x) {
        final t = (x / w - .5) * 2;
        return 22 + 34 * (1 - t * t);
      }

      final kids = <Widget>[Positioned.fill(child: CustomPaint(painter: _RopePainter()))];
      for (var i = 0; i < 7; i++) {
        final x = w * (i + .5) / 7;
        final state = i < hari - 1 || (i == hari - 1 && claimed) ? 'done' : i == hari - 1 ? 'now' : 'off';
        kids.add(Positioned(left: x - 30, top: ropeY(x) - 2, width: 60, child: _DayLantern(day: i + 1, amt: bonusLogin[i], state: state, big: i == 6)));
      }
      return Stack(clipBehavior: Clip.none, children: kids);
    });
  }
}

class _RopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Path()
      ..moveTo(-4, 20)
      ..quadraticBezierTo(s.width / 2, 96, s.width + 4, 20);
    canvas.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = alpha(C.gold, .55));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DayLantern extends StatelessWidget {
  final int day, amt;
  final String state;
  final bool big;
  const _DayLantern({required this.day, required this.amt, required this.state, required this.big});

  @override
  Widget build(BuildContext context) {
    final s = big ? 52.0 : 40.0;
    final lit = state != 'off';
    final now = state == 'now';
    final lbl = now ? C.goldLight : state == 'done' ? C.cream : C.mute;
    final body0 = Container(
      width: s,
      height: s * 1.22,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s),
        gradient: lit
            ? RadialGradient(center: const Alignment(0, -.25), colors: [const Color(0xFFFFF1BF), now ? const Color(0xFFF07A2A) : const Color(0xFFD8742E)], stops: const [0, .72])
            : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5C1418), Color(0xFF3A090C)]),
        border: lit ? null : Border.all(color: alpha(C.gold, .35)),
        boxShadow: lit ? [BoxShadow(color: alpha(const Color(0xFFFFA032), now ? .6 : .3), blurRadius: now ? 26 : 14, spreadRadius: now ? 8 : 3)] : null,
      ),
      alignment: Alignment.center,
      child: state == 'done'
          ? const Ico('check', size: 18, color: Color(0xFF7A1414), stroke: 3)
          : big
              ? const Ico('star', size: 20, color: C.gold, stroke: 2)
              : null,
    );
    Widget lantern = Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 1.5, height: 12, color: alpha(C.gold, .6)),
      Container(width: s * .5, height: 4, decoration: BoxDecoration(color: const Color(0xFF2A0507), borderRadius: BorderRadius.circular(2))),
      body0,
      Container(width: s * .5, height: 4, decoration: BoxDecoration(color: const Color(0xFF2A0507), borderRadius: BorderRadius.circular(2))),
      Container(width: 2, height: 8, color: C.red),
    ]);
    if (now) lantern = Lantern0(child: lantern);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      lantern,
      const SizedBox(height: 8),
      Text('+$amt', style: body(16, w: FontWeight.w800, color: lbl)),
      Text(now ? 'Hari ini' : 'H$day', style: body(12, w: FontWeight.w700, color: lbl)),
    ]);
  }
}

/// Ayunan lembut untuk lampion hari ini.
class Lantern0 extends StatefulWidget {
  final Widget child;
  const Lantern0({super.key, required this.child});
  @override
  State<Lantern0> createState() => _Lantern0State();
}

class _Lantern0State extends State<Lantern0> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.rotate(alignment: Alignment.topCenter, angle: (Curves.easeInOut.transform(_c.value) - .5) * .16, child: child),
        child: widget.child,
      );
}
