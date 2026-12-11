import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'data.dart';
import 'icons.dart';
import 'state.dart';
import 'theme.dart';

// ---------------------------------------------------------------- ukuran layar

/// Jenis perangkat berdasarkan lebar layar.
enum Device { phone, tablet, desktop }

Device deviceOf(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  return w >= 1000 ? Device.desktop : w >= 600 ? Device.tablet : Device.phone;
}

/// Lebar maksimal isi halaman supaya nyaman dibaca di tablet dan laptop.
const double kContentMax = 760;

/// Lebar maksimal halaman utama di laptop (dipakai tata letak dua kolom).
const double kWideMax = 1180;

/// Muncul dengan halus (geser ke atas + memudar) saat pertama tampil.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int delay;
  final double dy;
  const FadeSlideIn({super.key, required this.child, this.delay = 0, this.dy = 18});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 520 + delay),
        curve: Interval(delay / (520 + delay), 1, curve: Curves.easeOutCubic),
        builder: (_, v, c) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * dy), child: c)),
        child: child,
      );
}

/// Menaruh isi di tengah dengan lebar maksimal.
class Bound extends StatelessWidget {
  final Widget child;
  final double max;
  const Bound({super.key, required this.child, this.max = kContentMax});
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: max), child: child),
      );
}

// ---------------------------------------------------------------- ikon

class Ico extends StatelessWidget {
  final String name;
  final double size;
  final Color color;
  final double stroke;
  const Ico(this.name, {super.key, this.size = 20, this.color = C.cream, this.stroke = 1.9});

  @override
  Widget build(BuildContext context) {
    final p = iconPaths[name] ?? iconPaths['spark']!;
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" '
        'stroke-width="$stroke" stroke-linecap="round" stroke-linejoin="round">$p</svg>';
    return SvgPicture.string(svg, width: size, height: size, theme: SvgTheme(currentColor: color));
  }
}

class ProdArt extends StatelessWidget {
  final String name;
  final double size;
  const ProdArt(this.name, {super.key, this.size = 42});
  @override
  Widget build(BuildContext context) => SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">${prodArt[name] ?? ''}</svg>',
        width: size,
        height: size,
      );
}

enum Tone { gold, coral, leaf, cream }

(Color, Color) toneColors(Tone t) => switch (t) {
      Tone.gold => (alpha(C.gold, .16), C.gold),
      Tone.coral => (alpha(const Color(0xFFFF7A5C), .16), C.coral),
      Tone.leaf => (alpha(C.leaf, .16), C.leaf),
      Tone.cream => (alpha(C.cream, .12), C.cream),
    };

class IconBox extends StatelessWidget {
  final String icon;
  final Tone tone;
  final double size, radius, iconSize;
  const IconBox(this.icon, {super.key, this.tone = Tone.gold, this.size = 40, this.radius = 12, this.iconSize = 19});
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = toneColors(tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
      alignment: Alignment.center,
      child: Ico(icon, size: iconSize, color: fg),
    );
  }
}

// ---------------------------------------------------------------- latar

/// Latar merah tua + bara api yang naik pelan.
class NightBg extends StatefulWidget {
  final Widget child;
  final bool embers;
  const NightBg({super.key, required this.child, this.embers = true});
  @override
  State<NightBg> createState() => _NightBgState();
}

class _NightBgState extends State<NightBg> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  final _seeds = List.generate(10, (i) => (Random(i * 7 + 3).nextDouble(), Random(i * 13 + 1).nextDouble(), 3.0 + (i % 2)));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(center: Alignment(0, -1.1), radius: 1.3, colors: [C.bgTop, C.bgMid, C.bgDeep], stops: [0, .5, 1]),
      ),
      child: Stack(children: [
        if (widget.embers)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, __) => CustomPaint(painter: _EmberPainter(_c.value, _seeds)),
                ),
              ),
            ),
          ),
        Positioned.fill(child: RepaintBoundary(child: widget.child)),
      ]),
    );
  }
}

class _EmberPainter extends CustomPainter {
  final double t;
  final List<(double, double, double)> seeds;
  _EmberPainter(this.t, this.seeds);
  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, off, r) in seeds) {
      final p = (t + off) % 1.0;
      final o = p < .1 ? p * 10 : 1 - p;
      final pos = Offset(x * size.width + p * 30, size.height * (1.05 - p));
      canvas.drawCircle(pos, r * (1 - p * .6) + 4, Paint()..color = alpha(const Color(0xFFFFAA3C), .25 * o)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawCircle(pos, r * (1 - p * .6) * .6, Paint()..color = alpha(const Color(0xFFFFC35A), o));
    }
  }

  @override
  bool shouldRepaint(_EmberPainter old) => old.t != t;
}

// ---------------------------------------------------------------- kontrol umum

/// Bungkus untuk semua yang bisa diketuk:
/// kursor tangan, sedikit membesar saat disorot, mengecil/memantul saat ditekan.
/// Pakai [builder] kalau tampilan ikut berubah saat disorot.
class Pressable extends StatefulWidget {
  final Widget? child;
  final Widget Function(BuildContext context, bool hover)? builder;
  final VoidCallback? onTap;
  final double scale;
  final double hover;
  const Pressable({super.key, this.child, this.builder, this.onTap, this.scale = .95, this.hover = 1.03}) : assert(child != null || builder != null);
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false, _hover = false;
  @override
  Widget build(BuildContext context) {
    final aktif = widget.onTap != null;
    final isi = widget.builder != null ? widget.builder!(context, _hover && aktif) : widget.child!;
    return MouseRegion(
      cursor: aktif ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) {
        if (aktif) setState(() => _hover = true);
      },
      onExit: (_) => setState(() {
        _hover = false;
        _down = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: aktif ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: aktif
            ? () {
                if (app.suara) HapticFeedback.selectionClick();
                widget.onTap!();
              }
            : null,
        child: AnimatedScale(
          scale: _down ? widget.scale : (_hover && aktif ? widget.hover : 1),
          duration: Duration(milliseconds: _down ? 120 : 260),
          curve: _down ? Curves.easeOut : Curves.easeOutBack,
          child: isi,
        ),
      ),
    );
  }
}

/// Mengambang pelan naik-turun (dipakai untuk ikan supaya terlihat hidup).
class Mengambang extends StatefulWidget {
  final Widget child;
  final double jarak;
  final int ms;
  final double delay;
  const Mengambang({super.key, required this.child, this.jarak = 5, this.ms = 2600, this.delay = 0});
  @override
  State<Mengambang> createState() => _MengambangState();
}

class _MengambangState extends State<Mengambang> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms))..repeat();
  @override
  void initState() {
    super.initState();
    _c.value = widget.delay.abs() % 1;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) {
            final t = _c.value * 2 * pi;
            return Transform.translate(
              offset: Offset(sin(t * 2) * widget.jarak * .35, sin(t) * widget.jarak),
              child: Transform.rotate(angle: cos(t) * .035, child: child),
            );
          },
          child: RepaintBoundary(child: widget.child),
        ),
      );
}

/// Kilau emas yang menyapu tombol sesekali.
class _Kilau extends StatefulWidget {
  final double radius;
  const _Kilau({required this.radius});
  @override
  State<_Kilau> createState() => _KilauState();
}

class _KilauState extends State<_Kilau> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final v = (_c.value / .5).clamp(0.0, 1.0);
              if (v <= 0 || v >= 1) return const SizedBox.expand();
              final x = -1.6 + v * 3.2;
              return DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(x - .5, -1),
                    end: Alignment(x + .5, 1),
                    colors: const [Color(0x00FFFFFF), Color(0x8CFFFFFF), Color(0x00FFFFFF)],
                    stops: const [.3, .5, .7],
                  ),
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),
      );
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? border;
  final Color? fill;
  final double radius;
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(12), this.border, this.fill, this.radius = 18});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: fill ?? const Color(0x42000000),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: border ?? alpha(C.gold, .24)),
        ),
        child: child,
      );
}

class GoldButton extends StatelessWidget {
  final String label;
  final String? icon;
  final VoidCallback? onTap;
  final double height;
  const GoldButton(this.label, {super.key, this.icon, this.onTap, this.height = 54});
  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    return Pressable(
      onTap: onTap,
      hover: 1.03,
      builder: (_, h) => Opacity(
        opacity: off ? .5 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          height: height,
          decoration: BoxDecoration(
            gradient: goldGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: alpha(h ? const Color(0xFFFFB347) : C.goldDeep, h ? .55 : .35), blurRadius: h ? 30 : 22, offset: Offset(0, h ? 10 : 8))],
          ),
          child: Stack(children: [
            if (!off && h) const Positioned.fill(child: _Kilau(radius: 16)),
            Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[
                  AnimatedRotation(turns: h ? -.04 : 0, duration: const Duration(milliseconds: 300), curve: Curves.easeOutBack, child: Ico(icon!, size: 18, color: C.ink, stroke: 2.2)),
                  const SizedBox(width: 8),
                ],
                Text(label, style: body(16, w: FontWeight.w800, color: C.ink)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class LineButton extends StatelessWidget {
  final String label;
  final String? icon;
  final VoidCallback? onTap;
  const LineButton(this.label, {super.key, this.icon, this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        builder: (_, h) => AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 54,
          decoration: BoxDecoration(
            color: h ? const Color(0xE6341008) : const Color(0xCC1A0304),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: alpha(C.gold, h ? .95 : .55), width: 1.5),
            boxShadow: h ? [BoxShadow(color: alpha(C.gold, .25), blurRadius: 18)] : const [],
          ),
          alignment: Alignment.center,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Ico(icon!, size: 18, color: C.goldLight, stroke: 2.2), const SizedBox(width: 8)],
            Text(label, style: body(15, w: FontWeight.w800, color: C.goldLight)),
          ]),
        ),
      );
}

class Bar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const Bar(this.value, this.color, {super.key, this.height = 7});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          height: height,
          child: Stack(children: [
            Positioned.fill(child: Container(color: const Color(0x59000000))),
            FractionallySizedBox(
              widthFactor: (value / 100).clamp(0, 1).toDouble(),
              child: Container(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(9), boxShadow: [BoxShadow(color: alpha(color, .4), blurRadius: 8)])),
            ),
          ]),
        ),
      );
}

class Pill extends StatelessWidget {
  final String text;
  final bool on;
  final VoidCallback? onTap;
  const Pill(this.text, {super.key, this.on = false, this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        hover: 1.06,
        builder: (_, h) => AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            gradient: on ? goldGradient : null,
            color: on ? null : (h ? const Color(0x66000000) : const Color(0x3D000000)),
            borderRadius: BorderRadius.circular(999),
            border: on ? null : Border.all(color: alpha(C.gold, h ? .7 : .28)),
          ),
          child: Center(widthFactor: 1, child: Text(text, style: body(13.5, w: on ? FontWeight.w800 : FontWeight.w600, color: on ? C.ink : C.cream))),
        ),
      );
}

class Tag extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const Tag(this.text, {super.key, this.bg = C.gold, this.fg = C.ink});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Text(text, style: body(12, w: FontWeight.w800, color: fg)),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  final EdgeInsets padding;
  const SectionTitle(this.text, {super.key, this.trailing, this.padding = const EdgeInsets.fromLTRB(0, 20, 0, 10)});
  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Row(children: [
          Expanded(child: Text(text, style: body(16, w: FontWeight.w800, color: C.white))),
          if (trailing != null) trailing!,
        ]),
      );
}

class LinkText extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const LinkText(this.text, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(text, style: body(13, w: FontWeight.w700, color: C.gold)),
          const Ico('chevR', size: 15, color: C.gold, stroke: 2.2),
        ]),
      );
}

class ListRow extends StatelessWidget {
  final String icon;
  final Tone tone;
  final String title;
  final String? sub;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool dim;
  const ListRow({super.key, required this.icon, this.tone = Tone.gold, required this.title, this.sub, this.trailing, this.onTap, this.dim = false});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: .98,
        hover: 1,
        builder: (_, h) => Opacity(
          opacity: dim ? .78 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            decoration: BoxDecoration(color: h ? alpha(C.gold, .09) : const Color(0x00000000), borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              AnimatedScale(
                scale: h ? 1.12 : 1,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutBack,
                child: AnimatedRotation(turns: h ? -.025 : 0, duration: const Duration(milliseconds: 320), curve: Curves.easeOutBack, child: IconBox(icon, tone: tone)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: body(14.5, w: FontWeight.w700, color: h ? C.goldLight : C.white)),
                  if (sub != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(sub!, style: body(12.5, color: C.mute))),
                ]),
              ),
              if (trailing != null) AnimatedSlide(offset: Offset(h && trailing is Chevron ? .3 : 0, 0), duration: const Duration(milliseconds: 220), child: trailing!),
            ]),
          ),
        ),
      );
}

class RowGroup extends StatelessWidget {
  final List<Widget> rows;
  const RowGroup(this.rows, {super.key});
  @override
  Widget build(BuildContext context) {
    final kids = <Widget>[];
    for (var k = 0; k < rows.length; k++) {
      if (k > 0) kids.add(Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 12), color: alpha(C.gold, .12)));
      kids.add(rows[k]);
    }
    return FadeSlideIn(child: Panel(padding: const EdgeInsets.symmetric(vertical: 2), child: Column(children: kids)));
  }
}

class Chevron extends StatelessWidget {
  const Chevron({super.key});
  @override
  Widget build(BuildContext context) => const Ico('chevR', size: 18, color: C.mute, stroke: 2);
}

class SoonTag extends StatelessWidget {
  const SoonTag({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: alpha(C.gold, .14), borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Ico('lock', size: 12, color: C.gold, stroke: 2.4),
          const SizedBox(width: 4),
          Text('Segera', style: body(12, w: FontWeight.w800, color: C.gold)),
        ]),
      );
}

class Toggle extends StatelessWidget {
  final bool on;
  const Toggle(this.on, {super.key});
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutBack,
        width: 46,
        height: 28,
        padding: const EdgeInsets.all(3),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          gradient: on ? goldGradient : null,
          color: on ? null : const Color(0x66000000),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: alpha(C.gold, .35)),
        ),
        child: Container(width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, color: on ? C.ink : C.mute)),
      );
}

// ---------------------------------------------------------------- koin & header

class GoldCoin extends StatefulWidget {
  final double size;
  final bool spin;
  const GoldCoin({super.key, this.size = 24, this.spin = true});
  @override
  State<GoldCoin> createState() => _GoldCoinState();
}

class _GoldCoinState extends State<GoldCoin> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 5));
  @override
  void initState() {
    super.initState();
    if (widget.spin) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final coin = Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(center: Alignment(-.3, -.4), colors: [Color(0xFFFFF1BF), Color(0xFFFFC94A), Color(0xFFD08A12)], stops: [0, .45, 1]),
        border: Border.all(color: const Color(0xFFA8650A), width: s * .06),
      ),
      alignment: Alignment.center,
      child: Ico('fish', size: s * .55, color: const Color(0xFFA8650A), stroke: 2.4),
    );
    return RepaintBoundary(
      child: AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final v = _c.value < .8 ? 0.0 : (_c.value - .8) / .2;
        return Transform(alignment: Alignment.center, transform: Matrix4.identity()..rotateY(v * 2 * pi), child: child);
      },
      child: coin,
    ),
    );
  }
}

class CoinChip extends StatelessWidget {
  const CoinChip({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => Container(
          height: 42,
          padding: const EdgeInsets.fromLTRB(9, 0, 14, 0),
          decoration: BoxDecoration(
            color: const Color(0x4D000000),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: alpha(C.gold, .55), width: 1.5),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const GoldCoin(),
            const SizedBox(width: 7),
            TweenAnimationBuilder<double>(
              tween: Tween(end: app.koin.toDouble()),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Text(fmt(v), style: body(15, w: FontWeight.w800, color: C.goldLight)),
            ),
          ]),
        ),
      );
}

class RoundIconButton extends StatelessWidget {
  final String icon;
  final VoidCallback onTap;
  final String label;
  final double size;
  const RoundIconButton(this.icon, this.label, this.onTap, {super.key, this.size = 42});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Pressable(
          onTap: onTap,
          hover: 1.12,
          builder: (_, h) => AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: h ? const Color(0xCC3A0C0A) : const Color(0x8C1E0406),
              border: Border.all(color: alpha(C.gold, h ? .95 : .5), width: 1.5),
              boxShadow: h ? [BoxShadow(color: alpha(C.gold, .35), blurRadius: 16)] : const [],
            ),
            alignment: Alignment.center,
            child: AnimatedRotation(turns: h ? .06 : 0, duration: const Duration(milliseconds: 300), curve: Curves.easeOutBack, child: Ico(icon, size: 20, color: C.goldLight, stroke: 2.2)),
          ),
        ),
      );
}

class ScreenHeader extends StatelessWidget {
  final String title;
  final bool back;
  final Widget? trailing;
  final bool coin;
  const ScreenHeader(this.title, {super.key, this.back = false, this.trailing, this.coin = true});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
        child: Row(children: [
          if (back) ...[RoundIconButton('chevL', 'Kembali', () => Navigator.of(context).maybePop(), size: 40), const SizedBox(width: 12)],
          Expanded(child: Text(title, style: display(30), maxLines: 1, overflow: TextOverflow.ellipsis)),
          if (trailing != null) trailing! else if (coin) const CoinChip(),
        ]),
      );
}

String fmt(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer();
  for (var k = 0; k < s.length; k++) {
    if (k > 0 && (s.length - k) % 3 == 0) b.write('.');
    b.write(s[k]);
  }
  return (n < 0 ? '-' : '') + b.toString();
}

// ---------------------------------------------------------------- navbar berlampu

class LanternNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const LanternNav({super.key, required this.index, required this.onTap});
  static const items = [('home', 'Beranda'), ('fish', 'Cupang'), ('joy', 'Main'), ('bag', 'Toko'), ('user', 'Akun')];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 74 + bottom,
      padding: EdgeInsets.only(bottom: bottom),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.navTop, C.navBot]),
        border: Border(top: BorderSide(color: alpha(C.gold, .18))),
        boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 28, offset: Offset(0, -12))],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var k = 0; k < items.length; k++) Expanded(child: _NavItem(icon: items[k].$1, label: items[k].$2, on: k == index, onTap: () => onTap(k))),
      ]),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon, label;
  final bool on;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: on,
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 1.16,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
          if (on) ...[
            Positioned(
              top: 0,
              bottom: 4,
              child: ClipPath(
                clipper: _ConeClipper(),
                child: Container(
                  width: 74,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x8CFFCE78), Color(0x14FFB45A), Color(0x00FFB45A)], stops: [0, .85, 1]),
                  ),
                ),
              ),
            ),
            Positioned(top: -1, child: Container(width: 1.5, height: 5, color: const Color(0xFF5A3A1A))),
            Positioned(
              top: 2,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFFF1C9),
                  boxShadow: [BoxShadow(color: Color(0xE6FFC86E), blurRadius: 8, spreadRadius: 3), BoxShadow(color: Color(0x80FFAA50), blurRadius: 22, spreadRadius: 6)],
                ),
              ),
            ),
          ],
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                AnimatedScale(scale: on ? 1.14 : 1, duration: const Duration(milliseconds: 600), curve: Curves.elasticOut, child: Ico(icon, size: 22, color: on ? C.goldLight : C.navOff)),
                const SizedBox(height: 3),
                Text(label, style: body(12, w: on ? FontWeight.w800 : FontWeight.w600, color: on ? C.goldLight : C.navOff)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Navigasi samping untuk tablet besar dan laptop.
class LanternRail extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const LanternRail({super.key, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [C.navBot, C.navTop]),
        border: Border(right: BorderSide(color: alpha(C.gold, .18))),
        boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 28, offset: Offset(12, 0))],
      ),
      child: SafeArea(
        right: false,
        child: Column(children: [
          const SizedBox(height: 22),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Image.asset('assets/img/logo.webp', width: 96)),
          const SizedBox(height: 28),
          for (var k = 0; k < LanternNav.items.length; k++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: _RailItem(icon: LanternNav.items[k].$1, label: LanternNav.items[k].$2, on: k == index, onTap: () => onTap(k)),
            ),
          const Spacer(),
          const Padding(padding: EdgeInsets.only(bottom: 18), child: CoinChipSmall()),
        ]),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  final String icon, label;
  final bool on;
  final VoidCallback onTap;
  const _RailItem({required this.icon, required this.label, required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
        selected: on,
        button: true,
        label: label,
        child: Pressable(
          onTap: onTap,
          scale: .94,
          hover: 1.06,
          builder: (_, h) => Stack(clipBehavior: Clip.none, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              height: 74,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: on ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x59FFCE78), Color(0x14FFB45A)]) : null,
                color: !on && h ? alpha(C.gold, .08) : null,
                border: on ? Border.all(color: alpha(C.gold, .45)) : (h ? Border.all(color: alpha(C.gold, .2)) : null),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                AnimatedScale(scale: on ? 1.14 : (h ? 1.08 : 1), duration: const Duration(milliseconds: 600), curve: Curves.elasticOut, child: Ico(icon, size: 22, color: on || h ? C.goldLight : C.navOff)),
                const SizedBox(height: 4),
                Text(label, style: body(12.5, w: on ? FontWeight.w800 : FontWeight.w600, color: on ? C.goldLight : C.navOff)),
              ]),
            ),
            if (on)
              Positioned(
                left: -14,
                top: 32,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFFFF1C9),
                    boxShadow: [BoxShadow(color: Color(0xE6FFC86E), blurRadius: 8, spreadRadius: 3), BoxShadow(color: Color(0x80FFAA50), blurRadius: 22, spreadRadius: 6)],
                  ),
                ),
              ),
          ]),
        ),
      );
}

class CoinChipSmall extends StatelessWidget {
  const CoinChipSmall({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => Column(children: [
          const GoldCoin(size: 30),
          const SizedBox(height: 4),
          Text(fmt(app.koin), style: body(14, w: FontWeight.w800, color: C.goldLight)),
        ]),
      );
}

class _ConeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(s.width * .4, 0)
    ..lineTo(s.width * .6, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(0, s.height)
    ..close();
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// ---------------------------------------------------------------- ikan

/// Foto ikan yang sudah dipotong, selalu menghadap kanan.
class FishImg extends StatelessWidget {
  final Jenis jenis;
  final double? width, height;
  final bool faceLeft;
  final ColorFilter? filter;
  /// Ikan mengambang pelan naik-turun.
  final bool hidup;
  const FishImg(this.jenis, {super.key, this.width, this.height, this.faceLeft = false, this.filter, this.hidup = false});
  @override
  Widget build(BuildContext context) {
    Widget img = Image.asset(jenis.img, width: width, height: height, fit: BoxFit.contain, filterQuality: FilterQuality.medium);
    if (filter != null) img = ColorFiltered(colorFilter: filter!, child: img);
    final flip = jenis.kiri != faceLeft;
    if (flip) img = Transform(alignment: Alignment.center, transform: Matrix4.diagonal3Values(-1, 1, 1), child: img);
    if (!hidup) return img;
    return Mengambang(delay: (jenis.id.hashCode % 100) / 100, ms: 2400 + jenis.id.length * 90, child: img);
  }
}

/// Panggung lampu hangat untuk kartu ikan (latar seragam di Lapak).
class WarmStage extends StatelessWidget {
  final Widget child;
  final double radius;
  const WarmStage({super.key, required this.child, this.radius = 0});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(fit: StackFit.expand, children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(center: Alignment(0, -.3), radius: .9, colors: [Color(0xFFD27A3A), Color(0xFF8E2A1A), Color(0xFF3A0A0B)], stops: [0, .48, 1]),
            ),
          ),
          Align(
            alignment: const Alignment(0, .9),
            child: FractionallySizedBox(
              widthFactor: .64,
              child: Container(height: 14, decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 10, spreadRadius: 1)])),
            ),
          ),
          child,
        ]),
      );
}

// ---------------------------------------------------------------- lampion & lampu

class Lantern extends StatefulWidget {
  final double size;
  final Color color;
  final double delay;
  final double rope;
  const Lantern({super.key, this.size = 20, this.color = const Color(0xFFF07A2A), this.delay = 0, this.rope = 40});
  @override
  State<Lantern> createState() => _LanternState();
}

class _LanternState extends State<Lantern> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 4500))..repeat(reverse: true);
  @override
  void initState() {
    super.initState();
    _c.value = (widget.delay.abs() % 1);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return RepaintBoundary(
      child: AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Transform.rotate(
        alignment: Alignment.topCenter,
        angle: (Curves.easeInOut.transform(_c.value) - .5) * .17,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 1.5, height: widget.rope, color: alpha(C.gold, .55)),
        Container(width: s * .5, height: 4, decoration: BoxDecoration(color: const Color(0xFF3A0A0A), borderRadius: BorderRadius.circular(2))),
        Container(
          width: s,
          height: s * 1.25,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s),
            gradient: RadialGradient(center: const Alignment(0, -.2), colors: [const Color(0xFFFFF1BF), widget.color], stops: const [0, .72]),
            boxShadow: [BoxShadow(color: alpha(const Color(0xFFFFA032), .38 + .22 * sin(_c.value * pi * 6)), blurRadius: 20 + 10 * sin(_c.value * pi * 4).abs(), spreadRadius: 6)],
          ),
        ),
        Container(width: s * .5, height: 4, decoration: BoxDecoration(color: const Color(0xFF3A0A0A), borderRadius: BorderRadius.circular(2))),
        Container(width: 2, height: 10, color: C.red),
      ]),
      ),
      ),
    );
  }
}

class BulbString extends StatefulWidget {
  const BulbString({super.key});
  @override
  State<BulbString> createState() => _BulbStringState();
}

class _BulbStringState extends State<BulbString> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: SizedBox(
        height: 30,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(painter: _BulbPainter(_c.value), size: Size.infinite),
        ),
        ),
      );
}

class _BulbPainter extends CustomPainter {
  final double t;
  _BulbPainter(this.t);
  static const cols = [Color(0xFFFFD27A), Color(0xFFFF8A5A), Color(0xFFFFF1BF)];
  @override
  void paint(Canvas canvas, Size size) {
    final n = (size.width / 26).ceil();
    for (var i = 0; i < n; i++) {
      final x = i * 26.0 + 6;
      final y = 6 + 10 * sin(i / 14 * pi);
      final ph = ((t + i * .23) % 1);
      final on = ph < .5 ? 1.0 : .35;
      final c = cols[i % 3];
      canvas.drawCircle(Offset(x, y), 9, Paint()..color = alpha(c, .35 * on)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 7, height: 9), Paint()..color = alpha(c, .4 + .6 * on));
    }
  }

  @override
  bool shouldRepaint(_BulbPainter old) => old.t != t;
}

// ---------------------------------------------------------------- kantong plastik

Path bagPath(Size s) {
  final sx = s.width / 104, sy = s.height / 168;
  Offset p(double x, double y) => Offset(x * sx, y * sy);
  final path = Path()..moveTo(p(49, 0).dx, p(49, 0).dy);
  void l(double x, double y) => path.lineTo(p(x, y).dx, p(x, y).dy);
  void c(double a, double b, double c1, double d, double e, double f) {
    final q1 = p(a, b), q2 = p(c1, d), q3 = p(e, f);
    path.cubicTo(q1.dx, q1.dy, q2.dx, q2.dy, q3.dx, q3.dy);
  }

  l(55, 0);
  l(56.6, 10);
  c(59, 22, 76.6, 30, 87.6, 42);
  c(97.6, 53, 103.6, 70, 103.6, 98);
  c(103.6, 140, 82.6, 168, 52, 168);
  c(21.4, 168, .4, 140, .4, 98);
  c(.4, 70, 6.4, 53, 16.4, 42);
  c(27.4, 30, 45, 22, 47.4, 10);
  path.close();
  return path;
}

class _BagClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => bagPath(size);
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _BagOutline extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawPath(bagPath(s), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0x9EFFF0D2));
    final sx = s.width / 104, sy = s.height / 168;
    final hl = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()..moveTo(14 * sx, 66 * sy)..cubicTo(9 * sx, 80 * sy, 8 * sx, 100 * sy, 12 * sx, 118 * sy), hl..strokeWidth = 5..color = const Color(0x80FFFFFF));
    canvas.drawPath(Path()..moveTo(86 * sx, 70 * sy)..cubicTo(89 * sx, 76 * sy, 90 * sx, 82 * sy, 90 * sx, 88 * sy), hl..strokeWidth = 3..color = const Color(0x40FFFFFF));
    final fold = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = const Color(0x47FFF0D2);
    canvas.drawPath(Path()..moveTo(50 * sx, 12 * sy)..cubicTo(48 * sx, 22 * sy, 38 * sx, 30 * sy, 26 * sx, 38 * sy), fold);
    canvas.drawPath(Path()..moveTo(54 * sx, 12 * sy)..cubicTo(56 * sx, 22 * sy, 66 * sx, 30 * sy, 78 * sx, 38 * sy), fold);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(46.5 * sx, 3 * sy, 11 * sx, 5 * sy), const Radius.circular(2)), Paint()..color = const Color(0xFFD6453A));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WaterPainter extends CustomPainter {
  final double t;
  _WaterPainter(this.t);
  @override
  void paint(Canvas canvas, Size s) {
    void wave(double level, Color c, double ph) {
      final path = Path()..moveTo(0, s.height);
      for (double x = 0; x <= s.width; x += 4) {
        path.lineTo(x, s.height * level + sin(x / s.width * 2 * pi + t * 2 * pi + ph) * 3.5);
      }
      path
        ..lineTo(s.width, s.height)
        ..close();
      canvas.drawPath(path, Paint()..color = c);
    }

    wave(.37, const Color(0x4DFFBE6E), 0);
    wave(.41, const Color(0x42FFA050), 1.7);
  }

  @override
  bool shouldRepaint(_WaterPainter old) => old.t != t;
}

/// Kantong plastik berisi cupang yang menggantung dan berayun.
class HangingBag extends StatefulWidget {
  final Jenis jenis;
  final String? tag;
  final String? label;
  final double rope;
  final double delay;
  final VoidCallback? onTap;
  const HangingBag(this.jenis, {super.key, this.tag, this.label, this.rope = 24, this.delay = 0, this.onTap});
  @override
  State<HangingBag> createState() => _HangingBagState();
}

class _HangingBagState extends State<HangingBag> with TickerProviderStateMixin {
  late final AnimationController _swing = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600))..repeat(reverse: true);
  late final AnimationController _water = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
  late final AnimationController _fish = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat(reverse: true);
  late final AnimationController _poke = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  bool _hover = false;

  void _goyang() {
    _poke.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    _swing.value = widget.delay.abs() % 1;
    _fish.value = (widget.delay.abs() * .7) % 1;
  }

  @override
  void dispose() {
    _swing.dispose();
    _water.dispose();
    _fish.dispose();
    _poke.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bag = SizedBox(
      width: 104,
      height: 168,
      child: Stack(children: [
        Positioned.fill(
          child: ClipPath(
            clipper: _BagClipper(),
            child: Stack(children: [
              Positioned.fill(child: Container(color: const Color(0x17FFF5E1))),
              Positioned.fill(child: AnimatedBuilder(animation: _water, builder: (_, __) => CustomPaint(painter: _WaterPainter(_water.value)))),
              AnimatedBuilder(
                animation: _fish,
                builder: (_, child) {
                  final v = Curves.easeInOut.transform(_fish.value);
                  return Positioned(left: 8 + (v - .5) * 11, top: 72 + (v - .5) * -6, child: Transform.rotate(angle: (v - .5) * -.08, child: child));
                },
                child: FishImg(widget.jenis, width: 86),
              ),
            ]),
          ),
        ),
        Positioned.fill(child: CustomPaint(painter: _BagOutline())),
      ]),
    );
    return RepaintBoundary(
      child: Semantics(
      button: widget.onTap != null,
      label: widget.label,
      child: MouseRegion(
        cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) {
          setState(() => _hover = true);
          _goyang();
        },
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
        onTap: () {
          _goyang();
          widget.onTap?.call();
        },
        child: AnimatedBuilder(
          animation: Listenable.merge([_swing, _poke]),
          builder: (_, child) {
            // Ayunan pelan terus-menerus + goyangan teredam saat disentuh.
            final p = _poke.value;
            final goyang = p == 0 || p == 1 ? 0.0 : sin(p * pi * 5) * (1 - p) * .22;
            return Transform.rotate(alignment: Alignment.topCenter, angle: (Curves.easeInOut.transform(_swing.value) - .5) * .24 + goyang, child: child);
          },
          child: AnimatedScale(
          scale: _hover ? 1.06 : 1,
          alignment: Alignment.topCenter,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutBack,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 9,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: const LinearGradient(colors: [Color(0xFFA88A55), Color(0xFFF3E6C4), Color(0xFFA88A55)]),
              ),
            ),
            Container(width: 2, height: widget.rope, color: const Color(0xFFE6D5A8)),
            bag,
            if (widget.tag != null) ...[
              Container(width: 1, height: 8, color: const Color(0xFFE9B85A)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: C.gold, borderRadius: BorderRadius.circular(6), boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 10, offset: Offset(0, 4))]),
                child: Text(widget.tag!, style: body(12.5, w: FontWeight.w800, color: C.ink)),
              ),
            ],
            if (widget.label != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(widget.label!, style: body(13, w: FontWeight.w700, color: C.cream))),
          ]),
          ),
        ),
        ),
      ),
      ),
    );
  }
}

class Bamboo extends StatelessWidget {
  final double height;
  const Bamboo({super.key, this.height = 11});
  @override
  Widget build(BuildContext context) => Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFE6B865), Color(0xFFB9822F), Color(0xFF7A4A16)], stops: [0, .45, 1]),
          boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: LayoutBuilder(
          builder: (_, c) => Stack(children: [
            for (double x = 92; x < c.maxWidth; x += 98) Positioned(left: x, top: 0, bottom: 0, child: Container(width: 3, color: const Color(0x8C3C1900))),
          ]),
        ),
      );
}

// ---------------------------------------------------------------- pesan & lembar

void toast(BuildContext context, String msg) {
  final m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(msg, style: body(14, w: FontWeight.w700, color: C.ink)),
    backgroundColor: C.paper,
    behavior: SnackBarBehavior.floating,
    margin: deviceOf(context) == Device.phone ? const EdgeInsets.fromLTRB(18, 0, 18, 96) : null,
    width: deviceOf(context) == Device.phone ? null : 420,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    duration: const Duration(milliseconds: 2200),
  ));
}

Future<T?> showSheet<T>(BuildContext context, Widget Function(BuildContext) builder) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 640),
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0xA6000000),
      builder: (ctx) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * .9),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF4E0E12), Color(0xFF2A0507)], stops: [0, .7]),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          border: Border(top: BorderSide(color: alpha(C.gold, .5), width: 1.5)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: alpha(C.cream, .3), borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 14),
              builder(ctx),
            ]),
          ),
        ),
      ),
    );

Future<bool?> confirmDialog(BuildContext context, {required String title, required String message, required String ok, bool danger = false, String batal = 'Batal'}) => showDialog<bool>(
      context: context,
      barrierColor: const Color(0xA6000000),
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF3E0B0E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: alpha(C.gold, .4))),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(title, style: display(24)),
            const SizedBox(height: 8),
            Text(message, style: body(14, color: C.mute, height: 1.4)),
            const SizedBox(height: 18),
            danger
                ? Pressable(
                    onTap: () => Navigator.pop(ctx, true),
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: C.danger, borderRadius: BorderRadius.circular(16)),
                      child: Text(ok, style: body(15.5, w: FontWeight.w800, color: C.white)),
                    ),
                  )
                : GoldButton(ok, onTap: () => Navigator.pop(ctx, true), height: 52),
            const SizedBox(height: 10),
            LineButton(batal, onTap: () => Navigator.pop(ctx, false)),
          ]),
          ),
        ),
      ),
    );

Widget sheetTitle(String t, [String? sub]) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t, style: display(26)),
      if (sub != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(sub, style: body(14, color: C.mute, height: 1.4))),
      const SizedBox(height: 14),
    ]);
