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

/// Zieht die Karten für ein Spiel. Tabu und Geräusche haben eigene Stapel,
/// weil nicht jeder Begriff dafür taugt.
class Deck {
  Deck({required this.mode, required Iterable<String> categories, this.withChallenges = false, Random? random})
    : _random = random ?? Random() {
    final words = {for (final c in categories) ...?categoryWords[c]};
    _words = _Pile(words.isEmpty ? {for (final w in categoryWords.values) ...w} : words, _random);
    _sounds = _Pile(soundWords, _random);
    _taboo = _Pile(tabooCards.keys, _random);
  }

  final GameMode mode;
  final bool withChallenges;
  final Random _random;
  late final _Pile _words, _sounds, _taboo;
  String? _last;

  WordCard draw() {
    final cardMode = mode == GameMode.mix ? GameMode.mixable[_random.nextInt(GameMode.mixable.length)] : mode;
    final taboo = cardMode == GameMode.taboo;
    final term = _last =
        (taboo
                ? _taboo
                : cardMode == GameMode.sound
                ? _sounds
                : _words)
            .draw(_last);
    return WordCard(
      term,
      cardMode,
      forbidden: taboo ? tabooCards[term]! : const [],
      challenge: withChallenges && cardMode == GameMode.pantomime
          ? challenges[_random.nextInt(challenges.length)]
          : null,
    );
  }
}

/// Gemischter Stapel. Ist er leer, wird neu gemischt.
class _Pile {
  _Pile(Iterable<String> all, this._random) : _all = all.toList();

  final List<String> _all;
  final Random _random;
  final List<String> _pile = [];

  /// [last] kommt nicht zweimal hintereinander.
  String draw(String? last) {
    if (_pile.isEmpty) {
      _pile
        ..addAll(_all)
        ..shuffle(_random);
    }
    if (_pile.length > 1 && _pile.last == last) _pile.insert(0, _pile.removeLast());
    return _pile.removeLast();
  }
}
