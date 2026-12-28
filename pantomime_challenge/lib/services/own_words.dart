import 'package:shared_preferences/shared_preferences.dart';

/// Eigene Wörter der Gruppe: Freunde, Insider, Orte. Sie bleiben auf dem Gerät.
class OwnWords {
  factory OwnWords() => _instance;
  OwnWords._();
  static final _instance = OwnWords._();

  static const maxLength = 24;
  static const maxWords = 100;
  static const _keyWords = 'own_words', _keyActive = 'own_words_active';

  List<String> _words = [];
  bool _active = true;

  /// Zuletzt eingetippte zuerst.
  List<String> get words => List.unmodifiable(_words);
  bool get active => _active;

  /// Was im Spiel mitkommt.
  List<String> get inGame => _active ? words : const [];

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _words = prefs.getStringList(_keyWords) ?? [];
    _active = prefs.getBool(_keyActive) ?? true;
  }

  /// Nimmt ein Wort oder mehrere, mit Komma oder Zeile getrennt. Leere und
  /// doppelte fallen weg.
  Future<void> add(String input) async {
    for (final part in input.split(RegExp(r'[,;\n]'))) {
      var word = part.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (word.length > maxLength) word = word.substring(0, maxLength).trim();
      final known = _words.any((w) => w.toLowerCase() == word.toLowerCase());
      if (word.isEmpty || known || _words.length >= maxWords) continue;
      _words.insert(0, word);
    }
    await _save();
  }

  Future<void> remove(String word) async {
    _words.remove(word);
    await _save();
  }

  Future<void> setActive(bool value) async {
    _active = value;
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyWords, _words);
    await prefs.setBool(_keyActive, _active);
  }
}
