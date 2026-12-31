import 'dart:math';

import '../data/missions.dart' as data;
import 'look.dart';

class MissionPlayer {
  MissionPlayer(this.name, [this.look = const Look()]);

  final String name;
  final Look look;
  int score = 0;

  /// Wen dieser Spieler wozu bringen soll. Jede Runde neu.
  late MissionPlayer target;
  late String mission;

  /// Falsch „Panto!“ gerufen: in dieser Runde nicht mehr dabei.
  bool out = false;

  String get order => 'Bring ${target.name} dazu, $mission.';
}

/// Jeder will eine bestimmte Person heimlich zu etwas bringen. Wer es zuerst
/// schafft, holt den Punkt.
class MissionGame {
  factory MissionGame({required List<String> names, Map<String, Look> looks = const {}, Random? random}) {
    assert(names.length >= minPlayers);
    final r = random ?? Random();
    return MissionGame._(
      [for (final n in names) MissionPlayer(n, looks[n] ?? const Look())],
      _Pile(data.missions, r),
      _Pile(data.talkQuestions, r),
      r,
    );
  }

  MissionGame._(this.players, this._missions, this._questions, this._random) {
    deal();
  }

  static const minPlayers = 3, maxPlayers = 10, goal = 3;

  final List<MissionPlayer> players;
  final _Pile _missions, _questions;
  final Random _random;

  int round = 1;
  late String question;

  /// Wer die Runde geholt hat. Bleibt leer, wenn es niemand schafft.
  MissionPlayer? winner;

  List<MissionPlayer> get active => [
    for (final p in players)
      if (!p.out) p,
  ];

  List<MissionPlayer> get ranking => [...players]..sort((a, b) => b.score.compareTo(a.score));

  bool get finished => players.any((p) => p.score >= goal);

  /// Neue Ziele und Aufträge für alle. Die Ziele bilden einen Kreis: So hat es
  /// auf jeden genau einer abgesehen, und niemand auf sich selbst.
  void deal() {
    final ring = [...players]..shuffle(_random);
    for (final (i, p) in ring.indexed) {
      p.target = ring[(i + 1) % ring.length];
      p.mission = _missions.next();
      p.out = false;
    }
    winner = null;
    nextQuestion();
  }

  /// Wenn der Auftrag gerade nicht geht, etwa im Auto.
  void swapMission(MissionPlayer p) => p.mission = _missions.next();

  void nextQuestion() => question = _questions.next();

  void success(MissionPlayer p) {
    p.score++;
    winner = p;
  }

  void fail(MissionPlayer p) => p.out = true;

  void nextRound() {
    round++;
    deal();
  }

  /// Dieselben Leute von vorn. Schon gespielte Aufträge kommen zuletzt.
  MissionGame again() =>
      MissionGame._([for (final p in players) MissionPlayer(p.name, p.look)], _missions, _questions, _random);
}

/// Gemischter Stapel. Erst wenn alles dran war, geht es von vorn los.
class _Pile {
  _Pile(this._all, this._random);

  final List<String> _all;
  final Random _random;
  final _recent = <String>[], _left = <String>[];

  String next() {
    if (_left.isEmpty) {
      // Was eben erst dran war, kommt beim neuen Mischen ganz nach hinten.
      final late = _recent.reversed.take(_all.length ~/ 3).toSet();
      _left
        ..addAll([...late]..shuffle(_random))
        ..addAll([..._all.where((x) => !late.contains(x))]..shuffle(_random));
      _recent.clear();
    }
    _recent.add(_left.last);
    return _left.removeLast();
  }
}
