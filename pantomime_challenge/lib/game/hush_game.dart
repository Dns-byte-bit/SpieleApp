import 'dart:math';

import '../data/hush_words.dart';
import 'look.dart';

class HushPlayer {
  HushPlayer(this.name, [this.look = const Look()]);

  final String name;
  final Look look;
  int score = 0;
}

/// „Sag es nicht!“: Alle kennen das verbotene Wort, nur einer nicht. Reihum
/// wird gefragt und geantwortet. Fällt das Wort oder ist die Zeit um, zeigen
/// alle auf den, der es nicht kannte.
class HushGame {
  factory HushGame({required List<String> names, Map<String, Look> looks = const {}, Random? random}) {
    assert(names.length >= minPlayers);
    return HushGame._([for (final n in names) HushPlayer(n, looks[n] ?? const Look())], random ?? Random());
  }

  HushGame._(this.players, this._random)
    : _words = _Pile(hushWords, _random),
      _questions = _Pile(hushQuestions, _random) {
    deal();
  }

  static const minPlayers = 3, maxPlayers = 10, seconds = 120, foundPoints = 1, hiddenPoints = 2;

  /// So, wie sie sitzen.
  final List<HushPlayer> players;
  final Random _random;
  final _Pile _words, _questions;

  late String word, question;

  /// Kennt das Wort nicht.
  late HushPlayer clueless;

  /// Fragt als Erster.
  late HushPlayer starter;

  /// Auf wen die meisten gezeigt haben. Leer, wenn sie sich nicht einig waren.
  HushPlayer? accused;

  int round = 1;

  bool get found => accused == clueless;

  /// Neues Wort, neuer Ahnungsloser.
  void deal() {
    word = _words.next();
    question = _questions.next();
    clueless = players[_random.nextInt(players.length)];
    starter = players[_random.nextInt(players.length)];
    accused = null;
  }

  void nextQuestion() => question = _questions.next();

  void accuse(HushPlayer? p) {
    accused = p;
    if (!found) {
      clueless.score += hiddenPoints;
      return;
    }
    for (final q in players) {
      if (q != clueless) q.score += foundPoints;
    }
  }

  void nextRound() {
    round++;
    deal();
  }

  List<HushPlayer> get ranking => [...players]..sort((a, b) => b.score.compareTo(a.score));

  List<HushPlayer> get winners {
    final r = ranking;
    return r.where((p) => p.score == r.first.score).toList();
  }

  HushGame again() => HushGame._([for (final p in players) HushPlayer(p.name, p.look)], _random);
}

/// Gemischter Stapel: Nichts kommt doppelt, bis alles dran war.
class _Pile {
  _Pile(this._all, this._random);

  final List<String> _all;
  final Random _random;
  final List<String> _left = [];

  String next() {
    if (_left.isEmpty) _left.addAll([..._all]..shuffle(_random));
    return _left.removeLast();
  }
}
