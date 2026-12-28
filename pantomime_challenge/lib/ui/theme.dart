import 'package:flutter/material.dart';

/// Farben: Kobalt ist die Bühne, Gelb gehört allein der Hauptaktion.
abstract final class PantoColors {
  static const cobalt = Color(0xFF2340F0);
  static const cobaltDeep = Color(0xFF1428A8);
  static const coral = Color(0xFFFF6B4A);
  static const yellow = Color(0xFFFFCF24);
  static const yellowDeep = Color(0xFFD99A00);
  static const ink = Color(0xFF1B1036);
  static const muted = Color(0xFF6B6385);
  static const paper = Color(0xFFFFFFFF);
  static const mist = Color(0xFFF0EEF8);
  static const red = Color(0xFFE0203C);

  static const teams = [coral, cobalt, Color(0xFF17A57A), Color(0xFF9A55FF)];
}

/// Schrift der App. Gabarito liegt in der App und lädt nichts nach.
TextStyle pantoText({
  double fontSize = 17,
  FontWeight fontWeight = FontWeight.w500,
  Color? color,
  double height = 1.25,
  double? letterSpacing,
}) => TextStyle(
  fontFamily: 'Gabarito',
  fontSize: fontSize,
  fontWeight: fontWeight,
  color: color,
  height: height,
  letterSpacing: letterSpacing,
);

ThemeData pantoTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'Gabarito',
  scaffoldBackgroundColor: PantoColors.cobalt,
  colorScheme: ColorScheme.fromSeed(
    seedColor: PantoColors.cobalt,
    primary: PantoColors.cobalt,
    secondary: PantoColors.yellow,
    surface: PantoColors.paper,
    onSurface: PantoColors.ink,
  ),
  splashFactory: NoSplash.splashFactory,
);

/// Ruhiger Übergang zwischen Screens: kurz einblenden, leicht anheben.
Route<T> pantoRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 280),
  reverseTransitionDuration: const Duration(milliseconds: 200),
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (context, a, _, child) {
    final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
    final moving = !MediaQuery.disableAnimationsOf(context);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(begin: Offset(0, moving ? .04 : 0), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  },
);
