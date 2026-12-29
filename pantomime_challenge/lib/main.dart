import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'screens/home_screen.dart';
import 'services/own_words.dart';
import 'services/player_names.dart';
import 'services/settings_service.dart';
import 'services/statistics_service.dart';
import 'ui/figure.dart';
import 'ui/theme.dart';
import 'utils/sound_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Ein Dienst, der nicht startet, darf das Spiel nicht aufhalten.
  for (final start in [
    SettingsService().initialize,
    StatisticsService().initialize,
    OwnWords().initialize,
    PlayerNames().initialize,
    Figures.initialize,
  ]) {
    try {
      await start().timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Dienst startet nicht: $e');
    }
  }

  runApp(const PantoApp());
  unawaited(SoundHelper.warmUp());
}

class PantoApp extends StatelessWidget {
  const PantoApp({super.key, this.home = const HomeScreen()});

  final Widget home;

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    designSize: const Size(390, 844),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      title: 'Panto',
      debugShowCheckedModeBanner: false,
      theme: pantoTheme(),
      home: AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light, child: home),
    ),
  );
}
