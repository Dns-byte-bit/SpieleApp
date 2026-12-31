import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pantomime_challenge/data/scales.dart';
import 'package:pantomime_challenge/data/taboo_cards.dart';
import 'package:pantomime_challenge/data/words.dart';
import 'package:pantomime_challenge/data/hush_words.dart';
import 'package:pantomime_challenge/game/hush_game.dart';
import 'package:pantomime_challenge/game/pokerface_game.dart';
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
  test('Sag es nicht: Paare und Fragen sind sauber', () {
    final words = [
      for (final (a, b, _) in hushPairs) ...[a, b],
    ];
    final questions = [for (final (_, _, q) in hushPairs) ...q];
    expect(words.toSet(), hasLength(words.length));
    expect(questions.toSet(), hasLength(questions.length));
    for (final (a, b, q) in hushPairs) {
      expect(q, hasLength(3), reason: a);
      for (final text in q) {
        expect(text, endsWith('?'));
        final parts = text.toLowerCase().split(RegExp(r'[^a-zäöüß]+'));
        expect(parts.any((p) => p == a.toLowerCase() || p == b.toLowerCase()), isFalse, reason: '$a/$b: $text');
      }
    }
  });

  test('Sag es nicht: genau einer hat ein anderes Wort, Punkte stimmen', () {
    for (final n in [3, 5, 10]) {
      final r = Random(n);
      final g = HushGame(names: [for (var i = 0; i < n; i++) 'P$i'], random: r);
      final words = <String>{}, odd = <HushPlayer>{};
      var expected = {for (final p in g.players) p: 0};
      for (var i = 0; i < hushPairs.length; i++) {
        words.addAll([g.word, g.oddWord]);
        odd.add(g.odd);
        expect(g.players.where((p) => g.wordOf(p) == g.word), hasLength(n - 1));
        final starters = {g.starter};
        while (!g.lastQuestion) {
          g.nextQuestion();
          starters.add(g.starter);
        }
        expect(starters, hasLength(3), reason: 'jede Frage fängt ein anderer an');
        final accused = i % 4 == 0 ? null : g.players[r.nextInt(n)];
        g.accuse(accused);
        expect(g.found, accused == g.odd);
        expected = {
          for (final MapEntry(key: p, value: v) in expected.entries)
            p: v + (g.found ? (p == g.odd ? 0 : 1) : (p == g.odd ? 2 : 0)),
        };
        expect({for (final p in g.players) p: p.score}, expected);
        g.nextRound();
        expect((g.accused, g.questionNumber), (null, 1));
      }
      expect(words, hasLength(hushPairs.length * 2), reason: 'nichts doppelt, bis alles dran war');
      expect(odd, hasLength(n));
      expect(g.winners.every((p) => p.score == g.ranking.first.score), isTrue);
      expect(g.again().players.every((p) => p.score == 0), isTrue);
    }
  });

  test('Pokerface: reihum, Zahlen von 1 bis 100, bis einer übrig ist', () {
    for (final n in [2, 3, 10]) {
      for (var seed = 0; seed < 30; seed++) {
        final r = Random(seed);
        final g = PokerfaceGame(names: [for (var i = 0; i < n; i++) 'P$i'], random: r);
        while (!g.finished) {
          expect(g.previous, isNull, reason: 'jede Runde fängt klein an');
          for (var i = r.nextInt(12); i >= 0; i--) {
            expect(g.number, inInclusiveRange(1, 100));
            expect(g.current.out, isFalse);
            final (p, number) = (g.current, g.number);
            g.pass();
            expect(g.current, isNot(p));
            expect((g.previous!.player, g.previous!.number), (p, number), reason: 'bleibt anzweifelbar');
          }
          final loser = g.active[r.nextInt(g.active.length)];
          g.loseHeart(loser);
          if (g.finished) break;
          g.nextRound(loser);
          expect(g.current == loser, !loser.out, reason: 'wer verliert, fängt an');
        }
        expect(g.ranking.first, g.active.single);
        expect(g.round, inInclusiveRange((n - 1) * 3, n * 3 - 1));
        expect(g.again().players.every((p) => p.hearts == 3), isTrue);
      }
    }
  });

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
      expect(c.forbidden, hasLength(c.mode == GameMode.taboo ? 3 : 0), reason: c.term);
    }
  });

  test('Tabu-Karten: drei verschiedene Wörter, keins verrät den Begriff', () {
    tabooCards.forEach((term, words) {
      expect(words.toSet(), hasLength(3), reason: term);
      expect(words.map((w) => w.toLowerCase()), isNot(contains(term.toLowerCase())));
    });
  });

  test('Wavelength: 3 Punkte bei Volltreffer, daneben weniger, weit weg keine', () {
    expect(wavelengthPoints(.5, .5), 3);
    expect(wavelengthPoints(.45, .5), 3);
    expect(wavelengthPoints(.6, .5), 2);
    expect(wavelengthPoints(.3, .5), 1);
    expect(wavelengthPoints(.2, .5), 0);
  });

  test('Wavelength endet nach festen Runden, egal wie viele Punkte', () {
    final g = newGame(mode: GameMode.wavelength, fields: 2);
    for (var i = 0; i < 9; i++) {
      g.commitTurn(points: 3);
      expect(g.finished, isFalse, reason: 'Zug ${i + 1}');
    }
    g.commitTurn(points: 2);
    expect(g.finished, isTrue);
    expect(g.round, 5);
    expect(g.winners.single.name, 'T0');
  });

  test('ist ein Team im Ziel, ist die Runde als letzte erkennbar', () {
    final g = newGame(fields: 12)..commitTurn(points: 5);
    expect(g.lastRound, isFalse);
    g
      ..commitTurn(points: 5)
      ..commitTurn(points: 8);
    expect(g.lastRound, isTrue);
    expect(g.finished, isFalse);
  });

  test('Geräusche nur mit Begriffen, die man hören kann', () {
    for (final mode in [GameMode.sound, GameMode.mix]) {
      final d = Deck(mode: mode, categories: const ['Berufe'], random: Random(2));
      for (var i = 0; i < 200; i++) {
        final c = d.draw();
        if (c.mode == GameMode.sound) expect(soundWords, contains(c.term));
      }
    }
  });

  test('jede Art bekommt nur Begriffe, die zu ihr passen, aus jedem Thema genug', () {
    final all = {for (final w in categoryWords.values) ...w};
    expect(all.containsAll(mimeWords), isTrue);
    expect(all.containsAll(notDrawable), isTrue);
    for (final MapEntry(key: name, value: words) in categoryWords.entries) {
      expect(words.where(mimeWords.contains).length, greaterThanOrEqualTo(20), reason: name);
      expect(words.where((w) => !notDrawable.contains(w)).length, greaterThanOrEqualTo(20), reason: name);
    }
    final d = Deck(mode: GameMode.mix, categories: const [], random: Random(4));
    for (var i = 0; i < 400; i++) {
      final c = d.draw();
      if (c.mode == GameMode.pantomime) expect(mimeWords, contains(c.term));
      if (c.mode == GameMode.draw) expect(notDrawable, isNot(contains(c.term)));
    }
  });

  test('im Mix kommt kein Begriff doppelt, auch nicht in einer anderen Art', () {
    final d = Deck(mode: GameMode.mix, categories: const [], random: Random(5));
    final terms = [for (var i = 0; i < 150; i++) d.draw().term];
    expect(terms.toSet(), hasLength(150));
  });

  test('eigene Wörter kommen früh und genau einmal, nie bei Tabu oder Geräuschen', () {
    final own = [for (var i = 0; i < 10; i++) 'Freund $i'];
    for (var seed = 0; seed < 20; seed++) {
      final d = Deck(mode: GameMode.mix, categories: const [], ownWords: own, random: Random(seed));
      final cards = [for (var i = 0; i < 120; i++) d.draw()];
      final hits = cards.where((c) => own.contains(c.term)).toList();
      expect(hits.map((c) => c.term).toSet(), hasLength(10));
      expect(hits, hasLength(10));
      expect(hits.any((c) => c.mode == GameMode.taboo || c.mode == GameMode.sound), isFalse);
      expect(cards.take(15).any((c) => own.contains(c.term)), isTrue, reason: 'Start $seed');
    }
  });

  test('Begriffe sind kurz, einfach und nicht doppelt', () {
    for (final list in [...categoryWords.values, soundWords, tabooCards.keys.toList()]) {
      expect(list.length, greaterThanOrEqualTo(40));
      expect(list.toSet(), hasLength(list.length));
      for (final w in list) {
        expect(w.split(' ').length, lessThanOrEqualTo(2), reason: w);
        expect(w.length, lessThanOrEqualTo(20), reason: w);
      }
    }
    expect(scales.expand((s) => [s.$1, s.$2]).toSet(), hasLength(scales.length * 2));
  });
}
