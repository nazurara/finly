import 'package:flutter/material.dart';

/// Palet "pasar malam": merah tua, emas, krem. Tanpa biru/ungu.
class C {
  static const bgTop = Color(0xFF8E1F23);
  static const bgMid = Color(0xFF5E0F13);
  static const bgDeep = Color(0xFF360709);
  static const navTop = Color(0xFF1C0304);
  static const navBot = Color(0xFF0F0102);
  static const gold = Color(0xFFF2B640);
  static const goldLight = Color(0xFFFFD27A);
  static const goldDeep = Color(0xFFF2A23A);
  static const cream = Color(0xFFFFE9C7);
  static const white = Color(0xFFFFF3DF);
  static const mute = Color(0xFFDDB5A2);
  static const navOff = Color(0xFFCDA08C);
  static const ink = Color(0xFF4A0A0D);
  static const inkSoft = Color(0xFF8E3A2A);
  static const red = Color(0xFFC0392B);
  static const coral = Color(0xFFFF8A6B);
  static const leaf = Color(0xFFA9D373);
  static const sand = Color(0xFFE8C89A);
  static const danger = Color(0xFFE2452F);
  static const paper = Color(0xFFFFF1DC);
  static const paper2 = Color(0xFFFFE2B8);
}

Color alpha(Color c, double o) => c.withAlpha((o * 255).round().clamp(0, 255).toInt());

const goldGradient = LinearGradient(colors: [C.goldLight, C.goldDeep], begin: Alignment.topLeft, end: Alignment.bottomRight);
const paperGradient = LinearGradient(colors: [C.paper, C.paper2], begin: Alignment.topLeft, end: Alignment.bottomRight);

/// Judul besar (Bagel Fat One).
TextStyle display(double size, {Color color = C.white, bool shadow = true}) => TextStyle(
      fontFamily: 'Bagel',
      fontSize: size,
      height: 1.05,
      color: color,
      shadows: shadow ? const [Shadow(color: Color(0xCC5A0A0A), offset: Offset(0, 3))] : null,
    );

/// Teks isi (Figtree). Ukuran minimal 12 supaya mudah dibaca.
TextStyle body(double size, {FontWeight w = FontWeight.w400, Color color = C.cream, double? height}) =>
    TextStyle(fontFamily: 'Figtree', fontSize: size < 12 ? 12 : size, fontWeight: w, color: color, height: height);

ThemeData finlyTheme() => ThemeData(
      useMaterial3: true,
      fontFamily: 'Figtree',
      scaffoldBackgroundColor: C.bgDeep,
      colorScheme: ColorScheme.fromSeed(seedColor: C.red, brightness: Brightness.dark, primary: C.gold, surface: C.bgMid),
      splashFactory: InkSparkle.splashFactory,
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      pageTransitionsTheme: PageTransitionsTheme(builders: {
        for (final p in TargetPlatform.values) p: const ZoomPageTransitionsBuilder(),
      }),
    );
