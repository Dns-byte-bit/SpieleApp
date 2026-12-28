import '../game/game.dart';
import '../game/game_mode.dart';
import 'statistics_service.dart';

/// Schlüssel der Statistik. Bestehende Namen bleiben, damit alte Werte zählen.
String statisticsKey(GameMode mode) => switch (mode) {
  GameMode.pantomime => 'Pantomime',
  GameMode.mix => 'CharadeMaster',
  GameMode.wavelength => 'Wavelength',
  GameMode.draw => 'Zeichnen',
  GameMode.explain => 'Erklaeren',
  GameMode.taboo => 'Tabu',
  GameMode.sound => 'Geraeusche',
};

/// Hält ein beendetes Spiel in Statistik und Erfolgen fest.
Future<void> recordGame(Game game) async {
  final stats = StatisticsService();
  final s = game.settings;
  final best = game.ranking.first.score;
  await stats.addGameStatistic(
    gameMode: statisticsKey(s.mode),
    score: best,
    duration: s.seconds * game.round * game.teams.length,
    players: game.teams.length,
  );
  final data = stats.getStatistics();
  final total = data['total_games'] as int? ?? 0;
  final earned = {
    'first_game': true,
    'ten_games': total >= 10,
    'fifty_games': total >= 50,
    'high_score': best >= 20,
    'perfect_round': game.bestTurn >= 10,
    'speed_demon': s.seconds <= 30 && game.bestTurn >= 5,
    'team_player': game.teams.length >= 4,
    'charade_master': (data['CharadeMaster_games'] as int? ?? 0) >= 10,
  };
  for (final e in earned.entries) {
    if (e.value) await stats.addAchievement(e.key);
  }
}
