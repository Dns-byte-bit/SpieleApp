import 'package:flutter/services.dart';
import '../services/settings_service.dart';

/// Helper für Vibration/Haptic Feedback mit Settings-Integration
class VibrationHelper {
  static final SettingsService _settings = SettingsService();

  /// Haptic Feedback (prüft Settings)
  static void lightImpact() {
    if (!_settings.vibrationEnabled) return;
    try {
      HapticFeedback.lightImpact();
    } catch (e) {
      // Ignoriere Fehler auf nicht-mobilen Geräten
    }
  }

  /// Haptic Feedback - Medium
  static void mediumImpact() {
    if (!_settings.vibrationEnabled) return;
    try {
      HapticFeedback.mediumImpact();
    } catch (e) {
      // Ignoriere Fehler
    }
  }

  /// Haptic Feedback - Heavy
  static void heavyImpact() {
    if (!_settings.vibrationEnabled) return;
    try {
      HapticFeedback.heavyImpact();
    } catch (e) {
      // Ignoriere Fehler
    }
  }

  /// Selection Feedback
  static void selectionClick() {
    if (!_settings.vibrationEnabled) return;
    try {
      HapticFeedback.selectionClick();
    } catch (e) {
      // Ignoriere Fehler
    }
  }
}

