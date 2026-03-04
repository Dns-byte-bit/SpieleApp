import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Service für Auto-Save von Spielständen
class GameStateService {
  static const String _keyGameState = 'saved_game_state';
  
  static final GameStateService _instance = GameStateService._internal();
  factory GameStateService() => _instance;
  GameStateService._internal();

  /// Speichert Spielstand
  Future<void> saveGameState({
    required String gameMode,
    required Map<String, dynamic> gameData,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final gameState = {
      'gameMode': gameMode,
      'gameData': gameData,
      'timestamp': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_keyGameState, json.encode(gameState));
  }

  /// Lädt gespeicherten Spielstand
  Future<Map<String, dynamic>?> loadGameState() async {
    final prefs = await SharedPreferences.getInstance();
    final gameStateJson = prefs.getString(_keyGameState);
    if (gameStateJson == null) return null;
    
    try {
      final gameState = json.decode(gameStateJson) as Map<String, dynamic>;
      final timestamp = DateTime.parse(gameState['timestamp'] as String);
      
      // Prüfe ob Spielstand nicht älter als 24 Stunden ist
      if (DateTime.now().difference(timestamp).inHours > 24) {
        await clearGameState();
        return null;
      }
      
      return gameState;
    } catch (e) {
      return null;
    }
  }

  /// Löscht gespeicherten Spielstand
  Future<void> clearGameState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyGameState);
  }

  /// Prüft ob ein Spielstand existiert
  Future<bool> hasGameState() async {
    final gameState = await loadGameState();
    return gameState != null;
  }
}

