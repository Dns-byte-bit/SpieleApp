import 'dart:math';

import '../data/challenges.dart';
import '../data/taboo_cards.dart';
import '../data/words.dart';
import 'game_mode.dart';

/// Eine Spielkarte: Begriff, Darstellungsart und optionale Zusätze.
class WordCard {
  const WordCard(this.term, this.mode, {this.forbidden = const [], this.challenge});

  final String term;
  final GameMode mode;
  final List<String> forbidden;
  final String? challenge;
}

/// Zieht die Karten für ein Spiel. Jede Art bekommt nur Begriffe, die zu ihr
/// passen, und kein Begriff kommt doppelt, solange es noch neue gibt.
class Deck {
  Deck({
    required this.mode,
    required Iterable<String> categories,
    Iterable<String> ownWords = const [],
    this.withChallenges = false,
    Random? random,
  }) : _random = random ?? Random() {
    final all = {for (final list in categoryWords.values) ...list};
    final picked = {for (final c in categories) ...?categoryWords[c]};
    final words = picked.isEmpty ? all : picked;
    _own = _pile(ownWords);
    _piles = {
      GameMode.pantomime: _pile(words.where(mimeWords.contains)),
      GameMode.draw: _pile(words.where((w) => !notDrawable.contains(w))),
      GameMode.explain: _pile(words),
      GameMode.taboo: _pile(tabooCards.keys),
      GameMode.sound: _pile(soundWords),
    };
  }

  final GameMode mode;
  final bool withChallenges;
  final Random _random;
  late final Map<GameMode, List<String>> _piles;

  /// Eigene Wörter. Jedes kommt genau einmal pro Spiel.
  late final List<String> _own;

  /// Schon gespielte Begriffe, der letzte steht hinten.
  final List<String> _used = [];

  List<String> _pile(Iterable<String> words) => words.toList()..shuffle(_random);

  String _next(List<String> pile) {
    var i = pile.indexWhere((w) => !_used.contains(w));
    if (i < 0) {
      // Alles gespielt: neu mischen, nur der letzte Begriff wartet noch.
      final last = _used.last;
      _used.removeWhere((w) => w != last && pile.contains(w));
      pile.shuffle(_random);
      i = pile.indexWhere((w) => w != last);
    }
    _used.add(pile[i]);
    return pile[i];
  }

  WordCard draw() {
    final cardMode = mode == GameMode.mix ? GameMode.mixable[_random.nextInt(GameMode.mixable.length)] : mode;
    // Eigene Wörter sollen auffallen: sie kommen bei jeder zweiten Karte, die
    // dafür taugt. Tabu und Geräusche brauchen ihre eigenen Listen.
    final open = const [GameMode.pantomime, GameMode.draw, GameMode.explain].contains(cardMode);
    final own = open && _own.isNotEmpty && _random.nextBool();
    final term = own ? _own.removeLast() : _next(_piles[cardMode]!);
    if (own) _used.add(term);
    return WordCard(
      term,
      cardMode,
      forbidden: cardMode == GameMode.taboo ? tabooCards[term]! : const [],
      challenge: withChallenges && cardMode == GameMode.pantomime
          ? challenges[_random.nextInt(challenges.length)]
          : null,
    );
  }
}
