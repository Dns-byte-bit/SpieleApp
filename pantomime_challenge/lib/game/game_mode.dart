import 'package:flutter/material.dart';

/// Panto besteht aus zwei Spielen:
///
/// * Das Begriffe-Spiel: ein Team rät auf Zeit und läuft für jeden Treffer ein
///   Feld auf der Karte. Mix wechselt die Art, die anderen Modi bleiben bei einer.
/// * Wavelength: ohne Zeit und ohne Karte, nur mit Punkten über feste Runden.
///
/// Jeder Modus ist eine eigene Farbwelt mit einem 3D-Objekt aus assets/objects.
enum GameMode {
  mix('Mix', 'Jeder Begriff eine andere Art.', Color(0xFF2FC0EA), false),
  pantomime('Pantomime', 'Zeig es ohne ein Wort.', Color(0xFF2F62FF), true),
  draw('Zeichnen', 'Mal es, dein Team rät.', Color(0xFFE62F7F), true),
  explain('Erklären', 'Umschreib es, ohne es zu nennen.', Color(0xFF0F8F54), true),
  taboo('Tabu', 'Drei Wörter sind verboten.', Color(0xFF7A35E0), true),
  sound('Geräusche', 'Nur Geräusche, keine Sprache.', Color(0xFFFFB21E), false),
  wavelength(
    'Wavelength',
    'Eine Person gibt einen Hinweis, ihr Team sucht die Stelle.',
    Color(0xFFB4DC2A),
    false,
  );

  const GameMode(this.label, this.tagline, this.color, this.dark);

  final String label;
  final String tagline;
  final Color color;

  /// Dunkle Fläche: Schrift darauf ist weiß.
  final bool dark;

  /// Schriftfarbe auf der Fläche.
  Color get on => dark ? Colors.white : const Color(0xFF26120A);

  /// Modi, aus denen Mix würfelt.
  static const mixable = [pantomime, draw, explain, taboo, sound];

  /// Die Modi des Begriffe-Spiels. Sie laufen auf Zeit und auf der Karte.
  static const onMap = [mix, ...mixable];

  bool get usesMap => this != wavelength;

  /// Tabu und Geräusche haben eigene Begriffe.
  bool get usesCategories => const [mix, pantomime, draw, explain].contains(this);
  bool get allowsChallenges => this == pantomime || this == mix;
}
