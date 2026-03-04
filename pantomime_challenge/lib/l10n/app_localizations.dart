import 'package:flutter/material.dart';

/// Lokalisierungs-Klasse für die App
/// Diese Klasse kann später mit flutter_localizations erweitert werden
class AppLocalizations {
  final Locale locale;
  
  AppLocalizations(this.locale);
  
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }
  
  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
  
  // Strings für die App
  String get appTitle => locale.languageCode == 'en' ? 'Panto' : 'Panto';
  String get settings => locale.languageCode == 'en' ? 'Settings' : 'Einstellungen';
  String get premium => locale.languageCode == 'en' ? 'Premium' : 'Premium';
  String get play => locale.languageCode == 'en' ? 'Play' : 'Spielen';
  String get error => locale.languageCode == 'en' ? 'Error' : 'Fehler';
  String get success => locale.languageCode == 'en' ? 'Success' : 'Erfolg';
  String get ok => locale.languageCode == 'en' ? 'OK' : 'OK';
  String get cancel => locale.languageCode == 'en' ? 'Cancel' : 'Abbrechen';
  String get close => locale.languageCode == 'en' ? 'Close' : 'Schließen';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) => ['en', 'de'].contains(locale.languageCode);
  
  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }
  
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

