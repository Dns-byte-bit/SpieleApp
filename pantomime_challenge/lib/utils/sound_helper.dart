import 'package:audioplayers/audioplayers.dart';
import '../services/settings_service.dart';

/// Helper für Sound-Abhandlung mit Settings-Integration
class SoundHelper {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static final SettingsService _settings = SettingsService();

  /// Spielt einen Sound ab (prüft Settings)
  static Future<void> playSound(String assetPath) async {
    if (!_settings.soundEnabled) return;
    
    try {
      await _audioPlayer.play(
        AssetSource(assetPath),
        volume: _settings.soundVolume,
      );
    } catch (e) {
      // Ignoriere Sound-Fehler
    }
  }

  /// Spielt Tick-Sound ab
  static Future<void> playTick({bool fast = false}) async {
    if (fast) {
      await playSound('sounds/tick_fast.mp3');
    } else {
      await playSound('sounds/tick.mp3');
    }
  }

  /// Spielt Alarm-Sound ab
  static Future<void> playAlarm() async {
    await playSound('sounds/alarm.mp3');
  }

  /// Spielt Button-Sound ab (falls vorhanden)
  static Future<void> playButtonSound() async {
    // Kann später erweitert werden
    await playSound('sounds/tick.mp3');
  }

  /// Disposed den AudioPlayer (sollte am Ende der App aufgerufen werden)
  static Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}

