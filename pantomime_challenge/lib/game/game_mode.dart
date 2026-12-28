import 'package:flutter/material.dart';

/// Die Spielmodi. Jeder Modus hat eine eigene Vollfläche.
enum GameMode {
  pantomime('Pantomime', 'Zeig es ohne ein Wort.', Color(0xFF2340F0), true, Icons.accessibility_new_rounded),
  draw('Zeichnen', 'Mal es, dein Team rät.', Color(0xFFB59BFF), false, Icons.draw_rounded),
  explain('Erklären', 'Umschreib es, ohne es zu nennen.', Color(0xFF6FC3FF), false, Icons.chat_bubble_rounded),
  taboo('Tabu', 'Fünf Wörter sind verboten.', Color(0xFF6A2496), true, Icons.block_rounded),
  sound('Geräusche', 'Nur Geräusche, keine Sprache.', Color(0xFF4FD1A5), false, Icons.campaign_rounded),
  mix('Mix', 'Jeder Begriff eine andere Art.', Color(0xFFFFB3D1), false, Icons.shuffle_rounded),
  wavelength('Wavelength', 'Triff den Punkt auf der Skala.', Color(0xFF5A2BE8), true, Icons.speed_rounded);

  const GameMode(this.label, this.tagline, this.color, this.dark, this.icon);

  final String label;
  final String tagline;
  final Color color;

  /// Dunkle Fläche: Schrift darauf ist weiß.
  final bool dark;
  final IconData icon;

  /// Modi, aus denen Mix würfelt. Tabu fehlt, weil es eigene Karten braucht.
  static const mixable = [pantomime, draw, explain, sound];

  bool get usesCategories => this != taboo && this != wavelength;
  bool get usesTimer => this != wavelength;
  bool get allowsChallenges => this == pantomime || this == mix;
}
