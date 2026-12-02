import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF0E0B1A);
  static const nav = Color(0xFF120F22);
  static const card = Color(0xFF1A1630);
  static const pink = Color(0xFFFF2E93);
  static const orange = Color(0xFFFF8A3D);
  static const purple = Color(0xFF8E2DE2);
  static const green = Color(0xFF2ECC71);
  static const amber = Color(0xFFFFB020);
  static const textDim = Color(0xFF9A94B8);

  static const gradient = LinearGradient(colors: [pink, orange]);

  // Controller key colors (used by GameKey)
  static const keyA = Color(0xFF2ECC71); // green
  static const keyB = Color(0xFFFF3B4E); // red
  static const keyX = Color(0xFF3B82F6); // blue
  static const keyY = Color(0xFFFFC21A); // yellow
  static const keyBumper = Color(0xFF414A6E); // LB / RB / L1 / R1
  static const keyTrigger = Color(0xFF343A5A); // LT / RT / L2 / R2
  static const keyDpad = Color(0xFF2A2447); // d-pad arrows
  static const psCross = Color(0xFF4DA3FF);
  static const psCircle = Color(0xFFFF4D5E);
  static const psSquare = Color(0xFFFF7BC8);
  static const psTriangle = Color(0xFF35D6A0);
}

/// Theme-dependent colors. Always read with Pal.of(context) so the widget
/// rebuilds when the user switches between dark and light.
class Pal {
  final Color bg, nav, card, text, textSoft, textDim, border;
  const Pal._(this.bg, this.nav, this.card, this.text, this.textSoft,
      this.textDim, this.border);

  static const dark = Pal._(
    AppColors.bg,
    AppColors.nav,
    AppColors.card,
    Colors.white,
    Colors.white70,
    AppColors.textDim,
    Color(0x0FFFFFFF),
  );
  static const light = Pal._(
    Color(0xFFF4F2FA),
    Colors.white,
    Colors.white,
    Color(0xFF14111F),
    Color(0xFF3E3A55),
    Color(0xFF6E6A86),
    Color(0x1A000000),
  );

  static Pal of(BuildContext c) =>
      Theme.of(c).brightness == Brightness.light ? light : dark;
}

/// Bottom space that scrollable screens must leave free so their content is
/// not hidden behind the floating navigation bar.
const double kNavClearance = 104;

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.light ? Pal.light : Pal.dark;
  return ThemeData(
    useMaterial3: false,
    brightness: b,
    scaffoldBackgroundColor: p.bg,
    dividerColor: p.border,
    colorScheme: b == Brightness.light
        ? ColorScheme.light(
            primary: AppColors.pink,
            secondary: AppColors.orange,
            surface: p.card)
        : const ColorScheme.dark(
            primary: AppColors.pink,
            secondary: AppColors.orange,
            surface: AppColors.card),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      elevation: 0,
      centerTitle: true,
      foregroundColor: p.text,
      iconTheme: IconThemeData(color: p.text),
      titleTextStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: p.text,
      ),
    ),
  );
}
