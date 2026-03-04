# Sounds hinzufügen - Anleitung

## Aktuell vorhandene Sounds
- `tick.mp3` - Tick-Sound (langsam)
- `tick_fast.mp3` - Tick-Sound (schnell)
- `alarm.mp3` - Alarm-Sound

## Empfohlene zusätzliche Sounds

Du kannst folgende Sounds hinzufügen, um die App interessanter zu machen:

### 1. Erfolgs-Sounds
- `success.mp3` - Erfolgreiche Runde/richtige Antwort
- `achievement.mp3` - Achievement freigeschaltet
- `victory.mp3` - Spiel gewonnen

### 2. Button-Sounds
- `button_click.mp3` - Button-Klick
- `button_confirm.mp3` - Bestätigung

### 3. Spiel-Sounds
- `card_flip.mp3` - Karte umdrehen
- `round_start.mp3` - Runde startet
- `round_end.mp3` - Runde beendet

### 4. Feedback-Sounds
- `correct.mp3` - Richtige Antwort
- `wrong.mp3` - Falsche Antwort
- `skip.mp3` - Überspringen

## Wo Sounds hinzufügen?

1. **Dateien in `assets/sounds/` ablegen**
   - z.B. `assets/sounds/success.mp3`

2. **In `pubspec.yaml` registrieren:**
   ```yaml
   assets:
     - assets/sounds/tick.mp3
     - assets/sounds/tick_fast.mp3
     - assets/sounds/alarm.mp3
     - assets/sounds/success.mp3  # <-- Neue Sounds hier hinzufügen
   ```

3. **In `SoundHelper` verwenden:**
   ```dart
   await SoundHelper.playSound('sounds/success.mp3');
   ```

## Kostenlose Sound-Quellen

- **Freesound.org** - Kostenlose Sounds (Creative Commons)
- **Zapsplat.com** - Kostenlose Sounds (mit Account)
- **Pixabay.com** - Kostenlose Sounds und Musik
- **Adobe Stock** - Premium Sounds (kostenpflichtig)

## Empfohlene Sound-Eigenschaften

- **Format:** MP3 (komprimiert, klein)
- **Länge:** 0.5-2 Sekunden für Effekte
- **Lautstärke:** Normiert (nicht zu laut/leise)
- **Samplerate:** 44.1 kHz
- **Bitrate:** 128-192 kbps

## Beispiel: Erfolgs-Sound hinzufügen

1. Sound-Datei `success.mp3` in `assets/sounds/` ablegen
2. In `pubspec.yaml` hinzufügen
3. In `SoundHelper` verwenden:
   ```dart
   static Future<void> playSuccess() async {
     await playSound('sounds/success.mp3');
   }
   ```
4. Im Spiel verwenden:
   ```dart
   await SoundHelper.playSuccess();
   ```

