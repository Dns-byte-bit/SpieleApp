import 'dart:math';

import 'look.dart';

class PokerPlayer {
  PokerPlayer(this.name, [this.look = const Look()]);

  final String name;
  final Look look;
  int hearts = PokerfaceGame.startHearts;

  bool get out => hearts == 0;
}

/// Das alte Lügenmäxchen mit dem Handy als Becher: Jeder sieht heimlich eine
/// Zahl und muss laut mehr sagen als der Letzte. Wer nicht glaubt, ruft
/// „Panto!“. Was gesagt wurde, weiß nur die Gruppe, nicht die App.
class PokerfaceGame {
  factory PokerfaceGame({required List<String> names, Map<String, Look> looks = const {}, Random? random}) {
    assert(names.length >= minPlayers);
    return PokerfaceGame._([for (final n in names) PokerPlayer(n, looks[n] ?? const Look())], random ?? Random());
  }

  PokerfaceGame._(this.players, this._random) {
    current = players[_random.nextInt(players.length)];
    draw();
  }

  static const minPlayers = 2, maxPlayers = 10, startHearts = 3, maxNumber = 100;

  /// So, wie sie sitzen.
  final List<PokerPlayer> players;
  final Random _random;

  late PokerPlayer current;
  late int number;

  /// Wer zuletzt etwas behauptet hat, mit seiner echten Zahl. Fehlt am Anfang
  /// jeder Runde.
  ({PokerPlayer player, int number})? previous;

  int round = 1;

  List<PokerPlayer> get active => [
    for (final p in players)
      if (!p.out) p,
  ];

  bool get finished => active.length == 1;

  /// Wer noch Herzen hat, steht vorn.
  List<PokerPlayer> get ranking => [...players]..sort((a, b) => b.hearts.compareTo(a.hearts));

  void draw() => number = 1 + _random.nextInt(maxNumber);

  PokerPlayer _after(PokerPlayer p) {
    var i = players.indexOf(p);
    do {
      i = (i + 1) % players.length;
    } while (players[i].out);
    return players[i];
  }

  /// Alle glauben es, der Nächste ist dran.
  void pass() {
    previous = (player: current, number: number);
    current = _after(current);
    draw();
  }

  void loseHeart(PokerPlayer p) => p.hearts--;

  /// Wer das Herz verloren hat, fängt wieder klein an. Ist er raus, macht der
  /// Nächste weiter.
  void nextRound(PokerPlayer loser) {
    round++;
    previous = null;
    current = loser.out ? _after(loser) : loser;
    draw();
  }

  PokerfaceGame again() => PokerfaceGame._([for (final p in players) PokerPlayer(p.name, p.look)], _random);
}
