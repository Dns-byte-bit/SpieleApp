import 'package:flutter/material.dart';

/// Die Spielmodi. Jeder Modus ist eine eigene Farbwelt mit einem
/// 3D-Objekt aus assets/objects.
enum GameMode {
  pantomime('Pantomime', 'Zeig es ohne ein Wort.', Color(0xFF2F62FF), true),
  draw('Zeichnen', 'Mal es, dein Team rät.', Color(0xFFE62F7F), true),
  explain('Erklären', 'Umschreib es, ohne es zu nennen.', Color(0xFF0F8F54), true),
  taboo('Tabu', 'Fünf Wörter sind verboten.', Color(0xFF7A35E0), true),
  sound('Geräusche', 'Nur Geräusche, keine Sprache.', Color(0xFFFFB21E), false),
  mix('Mix', 'Jeder Begriff eine andere Art.', Color(0xFF2FC0EA), false),
  wavelength('Wavelength', 'Triff den Punkt auf der Skala.', Color(0xFFB4DC2A), false);

  const GameMode(this.label, this.tagline, this.color, this.dark);

  final String label;
  final String tagline;
  final Color color;

  /// Dunkle Fläche: Schrift darauf ist weiß.
  final bool dark;

  /// Schriftfarbe auf der Fläche.
  Color get on => dark ? Colors.white : const Color(0xFF26120A);

  /// Modi, aus denen Mix würfelt. Tabu fehlt, weil es eigene Karten braucht.
  static const mixable = [pantomime, draw, explain, sound];

  bool get usesCategories => this != taboo && this != wavelength;
  bool get usesTimer => this != wavelength;
  bool get allowsChallenges => this == pantomime || this == mix;
}
