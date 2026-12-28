import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pantomime_challenge/services/settings_service.dart';
import 'package:pantomime_challenge/services/statistics_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('SettingsService', () {
    test('should initialize with default values', () async {
      final service = SettingsService();
      await service.initialize();
      
      expect(service.timerSeconds, 60);
      expect(service.soundEnabled, true);
      expect(service.vibrationEnabled, true);
      expect(service.soundVolume, 1.0);
      expect(service.darkMode, false);
    });

    test('should save and load timer seconds', () async {
      final service = SettingsService();
      await service.initialize();
      
      await service.setTimerSeconds(90);
      expect(service.timerSeconds, 90);
    });

    test('should save and load sound settings', () async {
      final service = SettingsService();
      await service.initialize();
      
      await service.setSoundEnabled(false);
      expect(service.soundEnabled, false);
      
      await service.setSoundVolume(0.5);
      expect(service.soundVolume, 0.5);
    });
  });

  group('StatisticsService', () {
    test('should initialize with empty statistics', () async {
      final service = StatisticsService();
      await service.initialize();
      await service.resetStatistics();
      
      expect(service.getStatistics().isEmpty, true);
      expect(service.getHighScores().isEmpty, true);
      expect(service.getAchievements().isEmpty, true);
    });

    test('should add game statistics', () async {
      final service = StatisticsService();
      await service.initialize();
      await service.resetStatistics();
      
      await service.addGameStatistic(
        gameMode: 'Pantomime',
        score: 100,
        duration: 60,
        players: 2,
      );
      
      final stats = service.getStatistics();
      expect(stats['Pantomime_games'], 1);
      expect(stats['total_games'], 1);
    });

    test('should track high scores', () async {
      final service = StatisticsService();
      await service.initialize();
      await service.resetStatistics();
      
      await service.addGameStatistic(
        gameMode: 'Pantomime',
        score: 100,
        duration: 60,
        players: 2,
      );
      
      final highScores = service.getHighScores();
      expect(highScores.length, 1);
      expect(highScores.first['score'], 100);
    });

    test('should add achievements', () async {
      final service = StatisticsService();
      await service.initialize();
      await service.resetStatistics();
      
      await service.addAchievement('first_game');
      expect(service.hasAchievement('first_game'), true);
      expect(service.getAchievements().contains('first_game'), true);
    });
  });
}

