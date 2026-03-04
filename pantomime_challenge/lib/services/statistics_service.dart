import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Service für lokale Statistiken
class StatisticsService {
  static const String _keyStatistics = 'game_statistics';
  static const String _keyHighScores = 'high_scores';
  static const String _keyAchievements = 'achievements';
  
  static final StatisticsService _instance = StatisticsService._internal();
  factory StatisticsService() => _instance;
  StatisticsService._internal();

  Map<String, dynamic> _statistics = {};
  List<Map<String, dynamic>> _highScores = [];
  List<String> _achievements = [];

  /// Initialisiert den Service
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    
    final statsJson = prefs.getString(_keyStatistics);
    if (statsJson != null) {
      _statistics = json.decode(statsJson) as Map<String, dynamic>;
    }
    
    final highScoresJson = prefs.getString(_keyHighScores);
    if (highScoresJson != null) {
      _highScores = List<Map<String, dynamic>>.from(
        json.decode(highScoresJson) as List,
      );
    }
    
    final achievementsJson = prefs.getString(_keyAchievements);
    if (achievementsJson != null) {
      _achievements = List<String>.from(json.decode(achievementsJson) as List);
    }
  }

  /// Speichert Statistiken
  Future<void> _saveStatistics() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyStatistics, json.encode(_statistics));
    await prefs.setString(_keyHighScores, json.encode(_highScores));
    await prefs.setString(_keyAchievements, json.encode(_achievements));
  }

  /// Fügt eine Spielstatistik hinzu
  Future<void> addGameStatistic({
    required String gameMode,
    required int score,
    required int duration,
    required int players,
  }) async {
    final key = '${gameMode}_games';
    _statistics[key] = ((_statistics[key] as int?) ?? 0) + 1;
    
    final totalKey = 'total_games';
    _statistics[totalKey] = ((_statistics[totalKey] as int?) ?? 0) + 1;
    
    // High Score prüfen
    final highScoreKey = '${gameMode}_high_score';
    final currentHighScore = _statistics[highScoreKey] as int? ?? 0;
    if (score > currentHighScore) {
      _statistics[highScoreKey] = score;
      _highScores.add({
        'gameMode': gameMode,
        'score': score,
        'timestamp': DateTime.now().toIso8601String(),
      });
      _highScores.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
      if (_highScores.length > 10) {
        _highScores = _highScores.take(10).toList();
      }
    }
    
    await _saveStatistics();
  }

  /// Gibt Statistiken zurück
  Map<String, dynamic> getStatistics() {
    return Map<String, dynamic>.from(_statistics);
  }

  /// Gibt High Scores zurück
  List<Map<String, dynamic>> getHighScores() {
    return List<Map<String, dynamic>>.from(_highScores);
  }

  /// Fügt ein Achievement hinzu
  Future<void> addAchievement(String achievementId) async {
    if (!_achievements.contains(achievementId)) {
      _achievements.add(achievementId);
      await _saveStatistics();
    }
  }

  /// Gibt Achievements zurück
  List<String> getAchievements() {
    return List<String>.from(_achievements);
  }

  /// Prüft ob ein Achievement bereits freigeschaltet ist
  bool hasAchievement(String achievementId) {
    return _achievements.contains(achievementId);
  }

  /// Setzt Statistiken zurück
  Future<void> resetStatistics() async {
    _statistics.clear();
    _highScores.clear();
    _achievements.clear();
    await _saveStatistics();
  }
}

