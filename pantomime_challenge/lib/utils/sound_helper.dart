import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../services/settings_service.dart';

/// Alle Töne. Die Dateien erzeugt tools/make_sounds.py.
enum Sfx { start, right, foul, skip, tick, timeup, hop1, hop2, hop3, hop4, hop5, goal, win }

class SoundHelper {
  static const _hops = [Sfx.hop1, Sfx.hop2, Sfx.hop3, Sfx.hop4, Sfx.hop5];
  static final _players = <Sfx, Future<AudioPlayer>>{};

  /// Für Tests: bekommt jeden Ton, auch wenn der Sound aus ist.
  @visibleForTesting
  static void Function(Sfx)? onPlay;

  static String asset(Sfx sfx) => 'sounds/${sfx.name}.wav';

  /// Lädt alle Töne vor, damit der erste nicht zu spät kommt.
  static Future<void> warmUp() async {
    try {
      // Musik aus anderen Apps soll auf der Party weiterlaufen.
      await AudioPlayer.global.setAudioContext(
        const AudioContext(
          iOS: AudioContextIOS(options: [AVAudioSessionOptions.mixWithOthers]),
          android: AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Tonausgabe nicht eingestellt: $e');
    }
    for (final sfx in Sfx.values) {
      try {
        await _player(sfx);
      } catch (e) {
        debugPrint('Ton ${sfx.name} nicht geladen: $e');
      }
    }
  }

  static Future<AudioPlayer> _player(Sfx sfx) => _players[sfx] ??= () async {
    final player = AudioPlayer();
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setSource(AssetSource(asset(sfx)));
    return player;
  }();

  static Future<void> play(Sfx sfx) async {
    onPlay?.call(sfx);
    final settings = SettingsService();
    if (!settings.soundEnabled) return;
    try {
      final player = await _player(sfx);
      await player.stop();
      await player.setVolume(settings.soundVolume);
      await player.resume();
    } catch (e) {
      // Ein fehlender Ton darf das Spiel nie stören.
      _players.remove(sfx);
      debugPrint('Ton ${sfx.name} nicht abgespielt: $e');
    }
  }

  /// Hüpfer auf der Karte, von Feld zu Feld ein anderer Ton.
  static Future<void> playHop(int field) => play(_hops[field % _hops.length]);
}
