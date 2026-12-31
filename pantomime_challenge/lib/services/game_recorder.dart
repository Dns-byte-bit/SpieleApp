import '../game/game.dart';
import '../game/game_mode.dart';
import '../game/hush_game.dart';
import '../game/pokerface_game.dart';
import 'statistics_service.dart';

/// Schlüssel der Statistik. Namen nicht ändern, sonst fangen die Werte neu an.
String statisticsKey(GameMode mode) => switch (mode) {
  GameMode.pantomime => 'Pantomime',
  GameMode.mix => 'CharadeMaster',
  GameMode.wavelength => 'WavelengthPunkte',
  GameMode.draw => 'Zeichnen',
  GameMode.explain => 'Erklaeren',
  GameMode.taboo => 'Tabu',
  GameMode.sound => 'Geraeusche',
  GameMode.hush => 'SagEsNicht',
  GameMode.pokerface => 'Pokerface',
};

/// Hält ein beendetes Spiel in Statistik und Erfolgen fest.
Future<void> recordGame(Game game) async {
  final stats = StatisticsService();
  final s = game.settings;
  final best = game.ranking.first.score, map = s.mode.usesMap;
  await stats.addGameStatistic(
    gameMode: statisticsKey(s.mode),
    score: best,
    duration: s.seconds * game.round * game.teams.length,
    players: game.teams.length,
  );
  final data = stats.getStatistics();
  await _earn({
    ..._played(),
    'high_score': map && best >= 20,
    'perfect_round': map && game.bestTurn >= 10,
    'speed_demon': map && s.seconds <= 30 && game.bestTurn >= 5,
    'bullseye': !map && game.bestTurn == wavelengthZones.first.$1,
    'team_player': game.teams.length >= 4,
    'charade_master': (data['CharadeMaster_games'] as int? ?? 0) >= 10,
  });
}

/// Dasselbe für Pokerface. Eine Runde dauert etwa eine halbe Minute.
Future<void> recordPokerface(PokerfaceGame game) async {
  await StatisticsService().addGameStatistic(
    gameMode: statisticsKey(GameMode.pokerface),
    score: game.ranking.first.hearts,
    duration: 30 * game.round,
    players: game.players.length,
  );
  await _earn(_played());
}

/// Dasselbe für „Sag es nicht!“. Mit Herumgeben dauert eine Runde etwa zwei
/// Minuten.
Future<void> recordHush(HushGame game) async {
  await StatisticsService().addGameStatistic(
    gameMode: statisticsKey(GameMode.hush),
    score: game.ranking.first.score,
    duration: 120 * game.round,
    players: game.players.length,
  );
  await _earn(_played());
}

Map<String, bool> _played() {
  final total = StatisticsService().getStatistics()['total_games'] as int? ?? 0;
  return {'first_game': true, 'ten_games': total >= 10, 'fifty_games': total >= 50};
}

Future<void> _earn(Map<String, bool> earned) async {
  for (final e in earned.entries) {
    if (e.value) await StatisticsService().addAchievement(e.key);
  }
}
