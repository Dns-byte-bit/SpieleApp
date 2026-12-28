import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pantomime_challenge/data/taboo_cards.dart';
import 'package:pantomime_challenge/data/words.dart';
import 'package:pantomime_challenge/game/deck.dart';
import 'package:pantomime_challenge/game/game.dart';
import 'package:pantomime_challenge/game/game_mode.dart';
import 'package:pantomime_challenge/game/map_path.dart';

Game newGame({GameMode mode = GameMode.pantomime, int fields = 20, int teams = 2, bool challenges = false}) => Game(
  teams: [for (var i = 0; i < teams; i++) Team('T$i', i)],
  settings: GameSettings(mode: mode, fields: fields, challenges: challenges),
  random: Random(1),
);

void main() {
  test('jedes Team ist in jeder Runde einmal dran', () {
    final g = newGame(teams: 3, fields: 8);
    final order = <String>[];
    while (!g.finished) {
      order.add('${g.round}${g.team.name}');
      g.startTurn();
      g.commitTurn(points: 4);
    }
    expect(order, ['1T0', '1T1', '1T2', '2T0', '2T1', '2T2']);
  });

  test('Runde wird fertig gespielt, wer am weitesten kommt, gewinnt', () {
    final g = newGame(fields: 12)..commitTurn(points: 13);
    expect(g.finished, isFalse);
    expect(g.field(g.teams.first), 12);
    g.commitTurn(points: 15);
    expect(g.finished, isTrue);
    expect(g.winners.single.name, 'T1');
  });

  test('die Karte hat für jede Strecke genug Felder', () {
    expect(mapPath, hasLength(31));
    for (final p in mapPath) {
      expect(p.dx, inInclusiveRange(.05, .95));
      expect(p.dy, inInclusiveRange(.05, .95));
    }
  });

  test('Richtig zählt 1, Überspringen 0, Tabu-Verstoß -1', () {
    final g = newGame(mode: GameMode.taboo)..startTurn();
    for (final m in [Mark.right, Mark.right, Mark.right, Mark.skipped, Mark.foul]) {
      g.mark(g.current!, m);
    }
    g.endTurn();
    expect(g.turnPoints, 2);
    g.commitTurn();
    expect(g.teams.first.score, 2);
    expect(g.bestTurn, 3);
  });

  test('doppeltes Tippen auf dieselbe Karte zählt nur einmal', () {
    final g = newGame()..startTurn();
    final card = g.current!;
    expect(g.mark(card, Mark.right), isTrue);
    expect(g.mark(card, Mark.right), isFalse);
    expect(g.turnPoints, 1);
  });

  test('nach Ablauf der Zeit wird nichts mehr gezählt', () {
    final g = newGame()..startTurn();
    final card = g.current!;
    g.endTurn();
    g.endTurn();
    expect(g.mark(card, Mark.right), isFalse);
    expect(g.turn, hasLength(1));
  });

  test('Auswertung lässt sich korrigieren', () {
    final g = newGame()..startTurn();
    g.endTurn();
    g.toggle(g.turn.single);
    expect(g.turnPoints, 1);
  });

  test('Punktestand fällt nie unter null', () {
    final g = newGame(mode: GameMode.taboo)..startTurn();
    g.mark(g.current!, Mark.foul);
    g.commitTurn();
    expect(g.teams.first.score, 0);
  });

  test('Gleichstand hat mehrere Sieger', () {
    final g = newGame(fields: 4);
    g.commitTurn(points: 4);
    g.commitTurn(points: 4);
    expect(g.finished, isTrue);
    expect(g.winners, hasLength(2));
  });

  test('leerer Stapel wird neu gemischt, ohne direkte Wiederholung', () {
    final d = Deck(mode: GameMode.taboo, categories: const [], random: Random(3));
    final n = tabooCards.length;
    final drawn = [for (var i = 0; i < n * 3; i++) d.draw().term];
    expect(drawn.take(n).toSet(), hasLength(n));
    for (var i = 1; i < drawn.length; i++) {
      expect(drawn[i], isNot(drawn[i - 1]));
    }
  });

  test('unbekannte oder leere Kategorien liefern trotzdem Begriffe', () {
    expect(Deck(mode: GameMode.explain, categories: const []).draw().term, isNotEmpty);
    expect(Deck(mode: GameMode.explain, categories: const ['gibt es nicht']).draw().term, isNotEmpty);
  });

  test('nur Begriffe aus den gewählten Kategorien', () {
    final d = Deck(mode: GameMode.draw, categories: const ['Tiere']);
    for (var i = 0; i < 50; i++) {
      expect(categoryWords['Tiere'], contains(d.draw().term));
    }
  });

  test('Mix wechselt die Art, Challenges gibt es nur bei Pantomime', () {
    final g = newGame(mode: GameMode.mix, challenges: true);
    final cards = [for (var i = 0; i < 60; i++) g.deck.draw()];
    expect(cards.map((c) => c.mode).toSet(), GameMode.mixable.toSet());
    expect(GameMode.mixable, contains(GameMode.taboo));
    for (final c in cards) {
      expect(c.challenge != null, c.mode == GameMode.pantomime);
      expect(c.forbidden, hasLength(c.mode == GameMode.taboo ? 5 : 0), reason: c.term);
    }
  });

  test('Tabu-Karten: fünf verschiedene Wörter, keins verrät den Begriff', () {
    tabooCards.forEach((term, words) {
      expect(words.toSet(), hasLength(5), reason: term);
      expect(words.map((w) => w.toLowerCase()), isNot(contains(term.toLowerCase())));
    });
  });

  test('Wavelength: je näher, desto mehr Punkte', () {
    expect(wavelengthPoints(.5, .5), 10);
    expect(wavelengthPoints(.2, .5), 7);
    expect(wavelengthPoints(0, 1), 0);
  });
}
