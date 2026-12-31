import 'package:flutter/material.dart';

/// Panto besteht aus vier Spielen:
///
/// * Mix, das Begriffe-Spiel: ein Team rät auf Zeit und läuft für jeden Treffer
///   ein Feld auf der Karte. Mit jedem Begriff wechselt die Art, siehe [mixable].
/// * Wavelength: ohne Zeit und ohne Karte, nur mit Punkten über feste Runden.
/// * Sag es nicht!: Alle kennen das verbotene Wort, nur einer nicht.
/// * Pokerface: jeder für sich. Zahl anschauen, höher gehen, lügen.
///
/// Jeder Modus ist eine eigene Farbwelt mit einem 3D-Objekt aus assets/objects.
enum GameMode {
  mix('Mix', 'Mal zeigen, mal malen, mal erklären.', Color(0xFF2FC0EA), false),
  pantomime('Pantomime', 'Zeig es ohne ein Wort.', Color(0xFF2F62FF), true),
  draw('Zeichnen', 'Mal es, dein Team rät.', Color(0xFFE62F7F), true),
  explain('Erklären', 'Umschreib es, ohne es zu nennen.', Color(0xFF0F8F54), true),
  taboo('Tabu', 'Drei Wörter sind verboten.', Color(0xFF7A35E0), true),
  sound('Geräusche', 'Nur Geräusche, keine Sprache.', Color(0xFFFFB21E), false),
  wavelength('Wavelength', 'Tippt etwas ein und zeigt, wo es liegt. Das Team rät.', Color(0xFFB4DC2A), false),
  hush('Sag es nicht!', 'Alle kennen das verbotene Wort. Nur einer nicht.', Color(0xFF0B7F86), true),
  pokerface('Pokerface', 'Sag mehr als der Letzte. Lügen ist erlaubt.', Color(0xFF2F2C78), true);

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

  /// Die Spiele, die man auf dem Start wählen kann.
  static const games = [mix, hush, wavelength, pokerface];

  /// Ohne Teams, jeder spielt für sich.
  bool get solo => this == hush || this == pokerface;

  bool get usesMap => this != wavelength && !solo;

  bool get allowsChallenges => this == pantomime || this == mix;
}
