import 'package:shared_preferences/shared_preferences.dart';

/// Service für App-Einstellungen
class SettingsService {
  static const String _keyTimerSeconds = 'timer_seconds';
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyVibrationEnabled = 'vibration_enabled';
  static const String _keySoundVolume = 'sound_volume';
  static const String _keyDarkMode = 'dark_mode';
  
  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  // Defaults
  int _timerSeconds = 60;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  double _soundVolume = 1.0;
  bool _darkMode = false;

  // Getters
  int get timerSeconds => _timerSeconds;
  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  double get soundVolume => _soundVolume;
  bool get darkMode => _darkMode;

  /// Initialisiert die Settings
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _timerSeconds = prefs.getInt(_keyTimerSeconds) ?? 60;
    _soundEnabled = prefs.getBool(_keySoundEnabled) ?? true;
    _vibrationEnabled = prefs.getBool(_keyVibrationEnabled) ?? true;
    _soundVolume = prefs.getDouble(_keySoundVolume) ?? 1.0;
    _darkMode = prefs.getBool(_keyDarkMode) ?? false;
  }

  /// Setzt die Timer-Sekunden
  Future<void> setTimerSeconds(int seconds) async {
    _timerSeconds = seconds;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTimerSeconds, seconds);
  }

  /// Setzt Sound enabled/disabled
  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySoundEnabled, enabled);
  }

  /// Setzt Vibration enabled/disabled
  Future<void> setVibrationEnabled(bool enabled) async {
    _vibrationEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyVibrationEnabled, enabled);
  }

  /// Setzt die Sound-Lautstärke (0.0 - 1.0)
  Future<void> setSoundVolume(double volume) async {
    _soundVolume = volume.clamp(0.0, 1.0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keySoundVolume, _soundVolume);
  }

  /// Setzt Dark Mode
  Future<void> setDarkMode(bool enabled) async {
    _darkMode = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, enabled);
  }
}

