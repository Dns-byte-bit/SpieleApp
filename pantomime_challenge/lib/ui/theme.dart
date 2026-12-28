import 'package:flutter/material.dart';

/// Farben. Jeder Modus bringt seine eigene Farbwelt mit, siehe GameMode.
abstract final class PantoColors {
  /// Start und Ergebnis.
  static const orange = Color(0xFFFF5420);

  /// Einstellungen und andere ruhige Seiten mit viel kleiner Schrift.
  static const backstage = Color(0xFFA82C08);
  static const backstageCard = Color(0xFFC4401A);
  static const yellow = Color(0xFFFFCF24);
  static const ink = Color(0xFF26120A);
  static const muted = Color(0xFF75635B);
  static const paper = Color(0xFFFFFFFF);
  static const mist = Color(0xFFF5F0ED);
  static const red = Color(0xFFD0143A);

  static const teams = [Color(0xFFFF5420), Color(0xFF2F62FF), Color(0xFF12A566), Color(0xFF9A4DFF)];
}

/// Schrift der App: Figtree, ab w900 die dicke Titan One. Beide liegen in
/// der App und laden nichts nach.
TextStyle pantoText({
  double fontSize = 17,
  FontWeight fontWeight = FontWeight.w500,
  Color? color,
  double? height,
  double? letterSpacing,
}) {
  final display = fontWeight == FontWeight.w900;
  return TextStyle(
    fontFamily: display ? 'TitanOne' : 'Figtree',
    fontSize: fontSize,
    fontWeight: display ? FontWeight.w400 : fontWeight,
    color: color,
    height: height ?? (display ? 1.05 : 1.3),
    letterSpacing: letterSpacing,
  );
}

ThemeData pantoTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'Figtree',
  scaffoldBackgroundColor: PantoColors.orange,
  colorScheme: ColorScheme.fromSeed(
    seedColor: PantoColors.orange,
    primary: PantoColors.ink,
    secondary: PantoColors.orange,
    surface: PantoColors.paper,
    onSurface: PantoColors.ink,
  ),
  textSelectionTheme: TextSelectionThemeData(
    cursorColor: PantoColors.ink,
    selectionColor: PantoColors.orange.withValues(alpha: .3),
    selectionHandleColor: PantoColors.orange,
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
