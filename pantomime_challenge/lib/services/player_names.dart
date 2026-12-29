import 'package:shared_preferences/shared_preferences.dart';

import '../game/bluff_game.dart';

/// Wer bei Bluff mitspielt. Bleibt auf dem Gerät, damit man die Namen beim
/// nächsten Mal nicht wieder eintippen muss.
class PlayerNames {
  factory PlayerNames() => _instance;
  PlayerNames._();
  static final _instance = PlayerNames._();

  static const maxLength = 14;
  static const _key = 'player_names';

  List<String> _names = [];

  /// In der Reihenfolge, in der das Handy herumgeht.
  List<String> get names => List.unmodifiable(_names);

  Future<void> initialize() async {
    _names = (await SharedPreferences.getInstance()).getStringList(_key) ?? [];
  }

  /// Nimmt einen Namen oder mehrere, mit Komma oder Zeile getrennt.
  Future<void> add(String input) async {
    for (final part in input.split(RegExp(r'[,;\n]'))) {
      var name = part.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (name.length > maxLength) name = name.substring(0, maxLength).trim();
      final known = _names.any((n) => n.toLowerCase() == name.toLowerCase());
      if (name.isEmpty || known || _names.length >= BluffGame.maxPlayers) continue;
      _names.add(name);
    }
    await _save();
  }

  Future<void> remove(String name) async {
    _names.remove(name);
    await _save();
  }

  Future<void> _save() async => (await SharedPreferences.getInstance()).setStringList(_key, _names);
}
