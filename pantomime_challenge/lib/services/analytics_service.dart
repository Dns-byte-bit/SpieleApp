import 'package:flutter/foundation.dart';

/// Analytics Service für die App
/// Kann später mit Firebase Analytics oder anderen Services erweitert werden
class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  bool _enabled = true;

  /// Aktiviert/Deaktiviert Analytics
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// Loggt ein Event
  void logEvent(String name, {Map<String, dynamic>? parameters}) {
    if (!_enabled) return;
    
    if (kDebugMode) {
      debugPrint('Analytics Event: $name');
      if (parameters != null) {
        debugPrint('Parameters: $parameters');
      }
    }
    
    // TODO: Hier Firebase Analytics einbinden wenn aktiviert
    // FirebaseAnalytics.instance.logEvent(
    //   name: name,
    //   parameters: parameters,
    // );
  }

  /// Loggt einen Screen-View
  void logScreenView(String screenName) {
    if (!_enabled) return;
    
    if (kDebugMode) {
      debugPrint('Screen View: $screenName');
    }
    
    // TODO: Firebase Analytics Screen View
    // FirebaseAnalytics.instance.logScreenView(screenName: screenName);
  }

  /// Setzt eine User-Property
  void setUserProperty(String name, String? value) {
    if (!_enabled) return;
    
    if (kDebugMode) {
      debugPrint('User Property: $name = $value');
    }
    
    // TODO: Firebase Analytics User Property
    // FirebaseAnalytics.instance.setUserProperty(name: name, value: value);
  }

  /// Loggt einen Fehler
  void logError(String error, {StackTrace? stackTrace, Map<String, dynamic>? parameters}) {
    if (!_enabled) return;
    
    if (kDebugMode) {
      debugPrint('Analytics Error: $error');
      if (stackTrace != null) {
        debugPrint('Stack Trace: $stackTrace');
      }
      if (parameters != null) {
        debugPrint('Parameters: $parameters');
      }
    }
    
    // TODO: Firebase Crashlytics
    // FirebaseCrashlytics.instance.recordError(
    //   error,
    //   stackTrace,
    //   reason: 'Analytics Error',
    //   information: parameters,
    // );
  }
}

