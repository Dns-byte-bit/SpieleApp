import 'package:flutter/material.dart';

enum CharadeMode {
  pantomime('Pantomime', Icons.accessibility, 'Stelle das Wort nur mit Gesten dar'),
  drawing('Zeichnen', Icons.brush, 'Zeichne das Wort'),
  describe('Beschreiben', Icons.chat, 'Beschreibe das Wort ohne es zu nennen'),
  sound('Geräusche', Icons.volume_up, 'Mache Geräusche für das Wort');

  const CharadeMode(this.displayName, this.icon, this.description);
  final String displayName;
  final IconData icon;
  final String description;
}

