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

/// Gemischter Stapel. Ist er leer, wird neu gemischt.
class Deck {
  Deck({required this.mode, required Iterable<String> categories, this.withChallenges = false, Random? random})
    : _random = random ?? Random() {
    if (mode == GameMode.taboo) {
      _all = tabooCards.keys.toList();
    } else {
      _all = {for (final c in categories) ...?categoryWords[c]}.toList();
      if (_all.isEmpty) _all = categoryWords['Alltag']!.toSet().toList();
    }
  }

  final GameMode mode;
  final bool withChallenges;
  final Random _random;
  late List<String> _all;
  final List<String> _pile = [];
  String? _last;

  WordCard draw() {
    if (_pile.isEmpty) {
      _pile
        ..addAll(_all)
        ..shuffle(_random);
      // Nach dem Neumischen nicht denselben Begriff zweimal hintereinander.
      if (_pile.length > 1 && _pile.last == _last) {
        _pile.insert(0, _pile.removeLast());
      }
    }
    final term = _last = _pile.removeLast();
    final cardMode = mode == GameMode.mix ? GameMode.mixable[_random.nextInt(GameMode.mixable.length)] : mode;
    return WordCard(
      term,
      cardMode,
      forbidden: tabooCards[mode == GameMode.taboo ? term : ''] ?? const [],
      challenge: withChallenges && cardMode == GameMode.pantomime
          ? challenges[_random.nextInt(challenges.length)]
          : null,
    );
  }
}
