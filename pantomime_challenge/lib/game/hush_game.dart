import 'dart:math';

import '../data/hush_words.dart';
import 'look.dart';

class HushPlayer {
  HushPlayer(this.name, [this.look = const Look()]);

  final String name;
  final Look look;
  int score = 0;
}

/// „Sag es nicht!“: Jeder hat ein verbotenes Wort, einer ein anderes, und
/// niemand weiß, wer das ist. Auf jede Frage antworten alle reihum mit einem
/// Wort. Der eine sagt dabei leicht, was für die anderen verboten ist. Danach
/// zeigen alle auf ihn.
class HushGame {
  factory HushGame({required List<String> names, Map<String, Look> looks = const {}, Random? random}) {
    assert(names.length >= minPlayers);
    return HushGame._([for (final n in names) HushPlayer(n, looks[n] ?? const Look())], random ?? Random());
  }

  HushGame._(this.players, this._random) {
    deal();
  }

  static const minPlayers = 3, maxPlayers = 10, foundPoints = 1, hiddenPoints = 2;

  /// So, wie sie sitzen.
  final List<HushPlayer> players;
  final Random _random;

  /// Gemischter Stapel: Nichts kommt doppelt, bis alles dran war.
  final List<(String, String, List<String>)> _left = [];

  /// Das Wort der meisten und das des einen.
  late String word, oddWord;
  late HushPlayer odd;

  late List<String> questions;
  int _question = 0, _first = 0;

  int get questionNumber => _question + 1;
  String get question => questions[_question];
  bool get lastQuestion => _question == questions.length - 1;

  /// Antwortet als Erster, bei jeder Frage der Nächste.
  HushPlayer get starter => players[(_first + _question) % players.length];

  /// Auf wen die meisten gezeigt haben. Leer, wenn sie sich nicht einig waren.
  HushPlayer? accused;

  int round = 1;

  bool get found => accused == odd;

  String wordOf(HushPlayer p) => p == odd ? oddWord : word;

  void deal() {
    if (_left.isEmpty) _left.addAll([...hushPairs]..shuffle(_random));
    final (a, b, q) = _left.removeLast();
    final swap = _random.nextBool();
    word = swap ? b : a;
    oddWord = swap ? a : b;
    questions = q;
    _question = 0;
    _first = _random.nextInt(players.length);
    odd = players[_random.nextInt(players.length)];
    accused = null;
  }

  void nextQuestion() => _question++;

  void accuse(HushPlayer? p) {
    accused = p;
    if (!found) {
      odd.score += hiddenPoints;
      return;
    }
    for (final q in players) {
      if (q != odd) q.score += foundPoints;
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
