import 'package:shared_preferences/shared_preferences.dart';

import '../game/pokerface_game.dart';
import '../game/look.dart';

/// Wer bei den Spielen ohne Teams mitspielt und wie die Köpfe dazu aussehen. Bleibt auf
/// dem Gerät, damit man die Namen beim
/// nächsten Mal nicht wieder eintippen muss.
class PlayerNames {
  factory PlayerNames() => _instance;
  PlayerNames._();
  static final _instance = PlayerNames._();

  static const maxLength = 14;
  static const _key = 'player_names', _lookKey = 'player_looks';

  List<String> _names = [];
  final _looks = <String, Look>{};

  /// In der Reihenfolge, in der das Handy herumgeht.
  List<String> get names => List.unmodifiable(_names);

  Look lookOf(String name) => _looks[name] ?? const Look();

  Future<void> setLook(String name, Look look) async {
    _looks[name] = look;
    await _save();
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _names = prefs.getStringList(_key) ?? [];
    final looks = prefs.getStringList(_lookKey) ?? [];
    _looks.clear();
    for (final (i, n) in _names.indexed) {
      _looks[n] = i < looks.length ? Look.parse(looks[i]) : Look.random([..._looks.values]);
    }
  }

  /// Nimmt einen Namen oder mehrere, mit Komma oder Zeile getrennt.
  Future<void> add(String input) async {
    for (final part in input.split(RegExp(r'[,;\n]'))) {
      var name = part.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (name.length > maxLength) name = name.substring(0, maxLength).trim();
      final known = _names.any((n) => n.toLowerCase() == name.toLowerCase());
      if (name.isEmpty || known || _names.length >= PokerfaceGame.maxPlayers) continue;
      _names.add(name);
      _looks[name] = Look.random([..._looks.values]);
    }
    await _save();
  }

  Future<void> remove(String name) async {
    _names.remove(name);
    _looks.remove(name);
    await _save();
  }

  Future<void> _save() async {
    final looks = [for (final n in _names) '${lookOf(n)}'];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [..._names]);
    await prefs.setStringList(_lookKey, looks);
  }
}
