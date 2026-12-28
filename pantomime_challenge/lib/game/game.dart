import 'dart:math';

import 'deck.dart';
import 'game_mode.dart';

class Team {
  Team(this.name, this.colorIndex);

  String name;
  final int colorIndex;

  /// Gelaufene Felder, auch über das Ziel hinaus.
  int score = 0;
}

enum Mark {
  right(1),
  skipped(0),
  foul(-1);

  const Mark(this.points);
  final int points;
}

class TurnEntry {
  TurnEntry(this.card, this.mark);

  final WordCard card;
  Mark mark;
}

class GameSettings {
  const GameSettings({
    required this.mode,
    this.seconds = 60,
    this.fields = 20,
    this.categories = const {'Alltag', 'Tiere', 'Berufe'},
    this.challenges = false,
  });

  final GameMode mode;
  final int seconds;

  /// Länge der Strecke. Wer das letzte Feld erreicht, ist im Ziel.
  final int fields;
  final Set<String> categories;
  final bool challenges;

  GameSettings copyWith({GameMode? mode, int? seconds, int? fields, Set<String>? categories, bool? challenges}) =>
      GameSettings(
        mode: mode ?? this.mode,
        seconds: seconds ?? this.seconds,
        fields: fields ?? this.fields,
        categories: categories ?? this.categories,
        challenges: challenges ?? this.challenges,
      );
}

/// Ein ganzes Spiel: wer ist dran, was wurde erraten, wer führt.
class Game {
  Game({required this.teams, required this.settings, Random? random})
    : assert(teams.length >= 2),
      deck = Deck(
        mode: settings.mode,
        categories: settings.categories,
        withChallenges: settings.challenges && settings.mode.allowsChallenges,
        random: random,
      );

  final List<Team> teams;
  final GameSettings settings;
  final Deck deck;

  int round = 1;
  int _teamIndex = 0;
  bool finished = false;
  WordCard? current;
  final List<TurnEntry> turn = [];

  /// Meiste Treffer in einem Zug, für die Erfolge.
  int bestTurn = 0;

  Team get team => teams[_teamIndex];

  /// Feld auf der Karte, höchstens das Ziel.
  int field(Team t) => min(t.score, settings.fields);
  int get turnPoints => turn.fold(0, (sum, e) => sum + e.mark.points);
  int get turnHits => turn.where((e) => e.mark == Mark.right).length;

  void startTurn() {
    turn.clear();
    current = deck.draw();
  }

  /// Bewertet [card]. Eine Karte, die nicht mehr aktuell ist, wird ignoriert,
  /// damit doppeltes Tippen nicht doppelt zählt.
  bool mark(WordCard card, Mark mark) {
    if (!identical(card, current)) return false;
    turn.add(TurnEntry(card, mark));
    current = deck.draw();
    return true;
  }

  /// Zeit abgelaufen: der offene Begriff kommt als nicht erraten in die Liste.
  void endTurn() {
    final open = current;
    if (open == null) return;
    turn.add(TurnEntry(open, Mark.skipped));
    current = null;
  }

  /// Korrektur in der Auswertung.
  void toggle(TurnEntry entry) {
    entry.mark = entry.mark == Mark.right ? Mark.skipped : Mark.right;
  }

  /// Rückt das Team vor und gibt weiter. [points] nutzt Wavelength. Ist ein
  /// Team im Ziel, wird die Runde noch fertig gespielt, damit alle gleich oft
  /// dran waren.
  void commitTurn({int? points}) {
    if (finished) return;
    team.score = max(0, team.score + (points ?? turnPoints));
    bestTurn = max(bestTurn, turnHits);
    turn.clear();
    final roundOver = _teamIndex == teams.length - 1;
    if (roundOver && teams.any((t) => t.score >= settings.fields)) {
      finished = true;
      return;
    }
    _teamIndex = (_teamIndex + 1) % teams.length;
    if (roundOver) round++;
  }

  List<Team> get ranking => [...teams]..sort((a, b) => b.score.compareTo(a.score));

  List<Team> get winners {
    final best = teams.map((t) => t.score).reduce(max);
    return teams.where((t) => t.score == best).toList();
  }
}

/// Punkte in Wavelength: 10 bei Volltreffer, je weiter weg, desto weniger.
int wavelengthPoints(double guess, double target) => (10 - (guess - target).abs() * 10).round().clamp(0, 10);
