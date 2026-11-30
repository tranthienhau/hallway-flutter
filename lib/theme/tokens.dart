import 'package:flutter/material.dart';

/// Hallway design tokens, copied from design/brief.json (palette P29, AA-checked).
class C {
  static const bg = Color(0xFFF4FBFC);
  static const surface = Colors.white;
  static const surfaceAlt = Color(0xFFE6F4F7);
  static const accent = Color(0xFF00C2E8);
  static const accentFill = Color(0xFF00788F);
  static const accentPressed = Color(0xFF007087);
  static const accentTint = Color(0xFFDBF6FC);
  static const support = Color(0xFFFF7AB6);
  static const supportStrong = Color(0xFFFF529E);
  static const ink = Color(0xFF0C1C1F);
  static const ink2 = Color(0xFF3E5358);
  static const ink3 = Color(0xFF5A6F74);
  static const border = Color(0xFFD2E4E8);
  static const borderStrong = Color(0xFF669CA0);
  static const successFg = Color(0xFF0E7C3A);
  static const successTint = Color(0xFFE3F4E9);
  static const dangerFg = Color(0xFFCE2020);
  static const dangerTint = Color(0xFFFBE5E5);
  static const infoFg = Color(0xFF00748A);
  static const infoTint = Color(0xFFE0EFF2);
  /// Support pink darkened for text ("2 spots left"), 5.9:1 on white.
  static const spotsLeft = Color(0xFFB8135F);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentFill, accentPressed],
  );

  static const cardShadow = [
    BoxShadow(color: Color(0x0A0C1C1F), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F0C1C1F), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

class R {
  static const card = 20.0;
  static const control = 14.0;
  static const input = 12.0;
}

/// The design's five type sizes. Display uses Oswald; everything else Barlow Condensed
/// (IBM Plex Sans Arabic when the app runs in Arabic, set on the theme).
class T {
  static const display = TextStyle(fontFamily: 'Oswald', fontSize: 32, fontWeight: FontWeight.w600, color: C.ink, height: 1.2, letterSpacing: -0.3);
  static const title = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: C.ink, height: 1.25);
  static const body = TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: C.ink, height: 1.35);
  static const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: C.ink);
  static const caption = TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: C.ink2);
}

ThemeData buildTheme({required bool arabic}) {
  final family = arabic ? 'IBM Plex Sans Arabic' : 'Barlow Condensed';
  return ThemeData(
    useMaterial3: true,
    fontFamily: family,
    fontFamilyFallback: const ['IBM Plex Sans Arabic', 'Barlow Condensed'],
    scaffoldBackgroundColor: C.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: C.accentFill, primary: C.accentFill, surface: C.surface),
    splashFactory: InkRipple.splashFactory,
  );
}
