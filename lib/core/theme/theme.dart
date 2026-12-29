import 'package:flutter/material.dart';

abstract final class LvColors {
  static const paper = Color(0xFFF8F5EF);
  static const card = Color(0xFFFFFDF9);
  static const ink = Color(0xFF514B50);
  static const muted = Color(0xFF91878C);
  static const rose = Color(0xFFEBDDE2);
  static const rose2 = Color(0xFFD8BAC8);
  static const lavender = Color(0xFFC8B7D5);
  static const sage = Color(0xFFA9BCA3);
  static const sage2 = Color(0xFF7F987A);
  static const line = Color(0xFFE8E0D9);
  static const eyebrow = Color(0xFFA28E96);
  static const accent = Color(0xFFA8899A);
}

TextStyle _font(String family, double size, int weight, Color color) => TextStyle(
      fontFamily: family,
      fontSize: size,
      color: color,
      fontWeight: FontWeight.values[weight ~/ 100 - 1],
      fontVariations: [FontVariation('wght', weight.toDouble())],
    );

/// DM Sans for UI, Playfair for headings, Cormorant for words.
TextStyle sans(double size, {int weight = 400, Color color = LvColors.ink}) =>
    _font('DMSans', size, weight, color);
TextStyle display(double size, {int weight = 600, Color color = LvColors.ink}) =>
    _font('Playfair', size, weight, color);
TextStyle serif(double size, {int weight = 600, Color color = LvColors.ink}) =>
    _font('Cormorant', size, weight, color);

ThemeData lexiTheme() => ThemeData(
      useMaterial3: true,
      fontFamily: 'DMSans',
      scaffoldBackgroundColor: LvColors.paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: LvColors.sage2,
        surface: LvColors.paper,
        onSurface: LvColors.ink,
      ),
    );
