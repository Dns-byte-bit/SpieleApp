import 'dart:math';

import '../data/bluff_words.dart';
import 'look.dart';

/// Was in einer Runde alle zum Begriff machen.
enum BluffKind {
  move('eine Bewegung', 'Keine Geräusche, keine Wörter.'),
  sound('ein Geräusch', 'Keine Bewegungen, keine Wörter.'),
  word('ein Wort', 'Nur ein einziges, das dazu passt.');

  const BluffKind(this.label, this.rule);

  final String label;
  final String rule;
}

class BluffPlayer {
  BluffPlayer(this.name, [this.look = const Look()]);

  final String name;
  final Look look;
  int score = 0;
}

/// Alle sehen denselben Begriff, nur der Bluffer nicht. Reihum macht jeder
/// etwas dazu, danach zeigen alle auf eine Person.
class BluffGame {
  factory BluffGame({
    required List<String> names,
    Map<String, Look> looks = const {},
    Iterable<String> ownWords = const [],
    Random? random,
  }) {
    assert(names.length >= minPlayers);
    final r = random ?? Random();
    return BluffGame._(
      [for (final n in names) BluffPlayer(n, looks[n] ?? const Look())],
      ownWords.toList()..shuffle(r),
      {
        for (final e in bluffWords.entries) e.key: [...e.value]..shuffle(r),
      },
      [],
      r,
    );
  }

  BluffGame._(this.players, this._own, this._piles, this._used, this._random) {
    _deal();
  }

  static const minPlayers = 3, maxPlayers = 10;

  final List<BluffPlayer> players;
  final Random _random;
  final List<String> _own;
  final Map<BluffKind, List<String>> _piles;
  final List<String> _used;

  int round = 1;
  late String word;
  late BluffPlayer bluffer;

  /// Fängt an und ist nie der Bluffer: er hätte noch nichts gesehen.
  late BluffPlayer starter;

  /// Die Art wechselt mit jeder Runde und ist für alle gleich.
  BluffKind get kind => BluffKind.values[(round - 1) % BluffKind.values.length];

  List<BluffPlayer> get ranking => [...players]..sort((a, b) => b.score.compareTo(a.score));

  void _deal() {
    word = _nextWord();
    bluffer = players[_random.nextInt(players.length)];
    final others = [...players]..remove(bluffer);
    starter = others[_random.nextInt(others.length)];
  }

  String _nextWord() {
    // Zu einem Insider fällt einem kaum ein Geräusch ein.
    if (kind != BluffKind.sound && _own.isNotEmpty && _random.nextBool()) return _own.removeLast();
    final pile = _piles[kind]!;
    var i = pile.indexWhere((w) => !_used.contains(w));
    if (i < 0) {
      final last = _used.last;
      _used.removeWhere((w) => w != last && pile.contains(w));
      pile.shuffle(_random);
      i = pile.indexWhere((w) => w != last);
    }
    _used.add(pile[i]);
    return pile[i];
  }

  /// Neues Wort und neuer Bluffer in derselben Runde, etwa wenn jemand
  /// aus Versehen mitgelesen hat.
  void redeal() => _deal();

  /// Nicht erwischt: 2 Punkte für den Bluffer. Erwischt, aber das Wort erraten:
  /// 1 Punkt für ihn. Sonst 1 Punkt für alle anderen.
  void score({required bool caught, bool guessed = false}) {
    if (!caught) {
      bluffer.score += 2;
    } else if (guessed) {
      bluffer.score += 1;
    } else {
      for (final p in players) {
        if (p != bluffer) p.score += 1;
      }
    }
  }

  /// Dieselben Leute von vorn. Schon gespielte Wörter kommen zuletzt.
  BluffGame again() =>
      BluffGame._([for (final p in players) BluffPlayer(p.name, p.look)], _own, _piles, _used, _random);

  void nextRound() {
    round++;
    _deal();
  }
}
