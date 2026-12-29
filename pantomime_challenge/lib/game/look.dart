import 'dart:math';

import 'package:flutter/material.dart';

/// Wie der Kopf eines Spielers aussieht. Die Bilder dazu liegen in
/// assets/heads und kommen aus tools/render_heads.py.
@immutable
class Look {
  const Look({this.skin = 0, this.hair = 'short', this.tone = 1, this.extra = '', this.wall = 0});

  static const skins = ['Sehr hell', 'Hell', 'Mittel', 'Dunkel', 'Sehr dunkel'];

  /// Bildname und Beschriftung. Ohne Bildname bleibt der Kopf glatt.
  static const hairs = {
    'short': 'Kurz',
    'spiky': 'Stachelig',
    'curls': 'Locken',
    'long': 'Lang',
    'bob': 'Halblang',
    'pony': 'Zopf',
    'bun': 'Dutt',
    'buns': 'Zwei Dutts',
    '': 'Glatze',
    'scarf': 'Kopftuch',
    'beanie': 'Mütze',
    'cap': 'Kappe',
  };
  static const extras = {
    '': 'Nichts',
    'glasses': 'Brille',
    'shades': 'Sonnenbrille',
    'beard': 'Bart',
    'tache': 'Schnurrbart',
    'earrings': 'Ohrringe',
    'headphones': 'Kopfhörer',
    'flower': 'Blume',
  };

  /// Farbe von Haaren, Bart, Mütze oder Kopftuch.
  static const tones = {
    'Schwarz': Color(0xFF1E1613),
    'Braun': Color(0xFF5A3420),
    'Blond': Color(0xFFE8B64A),
    'Rot': Color(0xFFB5411F),
    'Grau': Color(0xFFB9B4B0),
    'Pink': Color(0xFFFF6FA8),
    'Blau': Color(0xFF2F8DFF),
    'Grün': Color(0xFF1FB573),
  };

  /// Farbe hinter dem Kopf, für jeden Platz am Tisch eine andere.
  static const walls = [
    Color(0xFFFFCF24),
    Color(0xFF7FD6F2),
    Color(0xFFFF8A5C),
    Color(0xFFB9E26A),
    Color(0xFFC9A6FF),
    Color(0xFFFFB3CF),
    Color(0xFF6FD9B0),
    Color(0xFFA9BEFF),
    Color(0xFFFFE08A),
    Color(0xFFE3D5C8),
  ];

  /// Für den Anfang, bis jemand den Kopf anpasst. [taken] sind die Köpfe der
  /// anderen: gleiche Frisuren und Farben gibt es erst, wenn alle weg sind.
  factory Look.random(Iterable<Look> taken, [Random? random]) {
    final r = random ?? Random();
    T fresh<T>(List<T> all, T Function(Look) of) {
      final used = taken.map(of).toSet(), free = [...all.where((x) => !used.contains(x))];
      return (free.isEmpty ? all : free)[r.nextInt(free.isEmpty ? all.length : free.length)];
    }

    return Look(
      skin: r.nextInt(skins.length),
      hair: fresh(const [
        'short',
        'spiky',
        'curls',
        'long',
        'bob',
        'pony',
        'bun',
        'buns',
        'beanie',
        'cap',
      ], (l) => l.hair),
      tone: r.nextInt(4),
      extra: const ['', '', 'glasses', 'headphones'][r.nextInt(4)],
      wall: fresh([for (var i = 0; i < walls.length; i++) i], (l) => l.wall),
    );
  }

  /// Unbekanntes wird zum Standard, damit alte Daten nie stören.
  factory Look.parse(String s) {
    final p = s.split(',');
    if (p.length != 5) return const Look();
    int at(int i, int count) => (int.tryParse(p[i]) ?? 0).clamp(0, count - 1);
    return Look(
      skin: at(0, skins.length),
      hair: hairs.containsKey(p[1]) ? p[1] : 'short',
      tone: at(2, tones.length),
      extra: extras.containsKey(p[3]) ? p[3] : '',
      wall: at(4, walls.length),
    );
  }

  final int skin, tone, wall;
  final String hair, extra;

  Color get toneColor => tones.values.elementAt(tone);
  Color get wallColor => walls[wall];
  bool get hasBeard => extra == 'beard' || extra == 'tache';

  /// Ob es überhaupt etwas zu färben gibt.
  bool get usesTone => hair.isNotEmpty || hasBeard;

  Look copyWith({int? skin, String? hair, int? tone, String? extra}) => Look(
    skin: skin ?? this.skin,
    hair: hair ?? this.hair,
    tone: tone ?? this.tone,
    extra: extra ?? this.extra,
    wall: wall,
  );

  @override
  String toString() => '$skin,$hair,$tone,$extra,$wall';

  @override
  bool operator ==(Object other) => other is Look && '$other' == '$this';

  @override
  int get hashCode => toString().hashCode;
}
