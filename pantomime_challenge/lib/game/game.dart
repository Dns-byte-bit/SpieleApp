import 'dart:math';

import 'deck.dart';
import 'game_mode.dart';

class Team {
  Team(this.name, this.colorIndex);

  String name;
  final int colorIndex;

  /// Gelaufene Felder, auch über das Ziel hinaus. In Wavelength die Punkte.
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
    this.rounds = 5,
    this.categories = const {},
    this.ownWords = const [],
    this.challenges = false,
  });

  final GameMode mode;
  final int seconds;

  /// Länge der Strecke. Wer das letzte Feld erreicht, ist im Ziel.
  final int fields;

  /// Runden in Wavelength. Danach gewinnt, wer die meisten Punkte hat.
  final int rounds;

  /// Leer heißt: alle.
  final Set<String> categories;

  /// Eigene Wörter der Gruppe, siehe OwnWords.
  final List<String> ownWords;
  final bool challenges;

  GameSettings copyWith({
    GameMode? mode,
    int? seconds,
    int? fields,
    int? rounds,
    Set<String>? categories,
    List<String>? ownWords,
    bool? challenges,
  }) => GameSettings(
    mode: mode ?? this.mode,
    seconds: seconds ?? this.seconds,
    fields: fields ?? this.fields,
    rounds: rounds ?? this.rounds,
    categories: categories ?? this.categories,
    ownWords: ownWords ?? this.ownWords,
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
        ownWords: settings.ownWords,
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

  /// Meiste Treffer in einem Zug, in Wavelength meiste Punkte. Für die Erfolge.
  int bestTurn = 0;

  Team get team => teams[_teamIndex];

  /// Ein Team ist im Ziel, diese Runde ist die letzte.
  bool get lastRound => settings.mode.usesMap ? teams.any((t) => t.score >= settings.fields) : round >= settings.rounds;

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

  /// Zählt den Zug und gibt weiter. [points] nutzt Wavelength. Die letzte Runde
  /// wird immer fertig gespielt, damit alle gleich oft dran waren.
  void commitTurn({int? points}) {
    if (finished) return;
    team.score = max(0, team.score + (points ?? turnPoints));
    bestTurn = max(bestTurn, points ?? turnHits);
    turn.clear();
    final roundOver = _teamIndex == teams.length - 1;
    if (roundOver && lastRound) {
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

/// Wie weit der Zeiger höchstens neben der Stelle liegen darf, für 3, 2 und 1 Punkt.
const wavelengthZones = [(3, .05), (2, .12), (1, .20)];

/// Punkte in Wavelength: 3 bei einem Volltreffer, 0 außerhalb der Zonen.
int wavelengthPoints(double guess, double target) {
  final off = (guess - target).abs() - 1e-9;
  for (final (points, reach) in wavelengthZones) {
    if (off <= reach) return points;
  }
  return 0;
}
