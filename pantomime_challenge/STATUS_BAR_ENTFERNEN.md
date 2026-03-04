# 📸 Statusleiste aus Screenshots entfernen

## ✅ Methode 1: In Preview (macOS) - SCHNELLSTE!

1. **Screenshot auf Desktop finden**
   - Screenshots werden automatisch auf dem Desktop gespeichert
   - Oder: Finder → Desktop

2. **Screenshot in Preview öffnen**
   - Doppelklick auf den Screenshot
   - Oder: Rechtsklick → "Öffnen mit" → "Vorschau"

3. **Zuschneiden-Tool aktivieren**
   - Klicke auf das **Zuschneiden-Symbol** (oder drücke `Cmd + K`)
   - Oder: `Tools` → `Crop`

4. **Statusleiste entfernen**
   - Ziehe den oberen Rand nach unten
   - Entferne ca. **44-50 Pixel** von oben
   - Die Statusleiste sollte komplett weg sein

5. **Speichern**
   - `Cmd + S` oder `File` → `Save`
   - Fertig! ✅

---

## ✅ Methode 2: Terminal-Befehl (automatisch)

```bash
# Screenshot automatisch zuschneiden (obere 50 Pixel entfernen)
# Ersetze "screenshot.png" mit deinem Dateinamen
sips -c 1242 2688 screenshot.png --out screenshot_cropped.png
```

---

## ✅ Methode 3: In der App ausblenden (permanent)

Falls du die Statusleiste dauerhaft in der App ausblenden willst:

**In `lib/main.dart`** (oder der jeweiligen Screen-Datei):

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    // Statusleiste ausblenden
    body: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: YourWidget(),
    ),
  );
}
```

**Oder einfacher - in jedem Screen:**

```dart
SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
```

---

## 🎯 Empfehlung

**Methode 1 (Preview)** ist am schnellsten:
- Screenshot öffnen
- Oben 44-50 Pixel abschneiden
- Speichern
- Fertig!

Das dauert pro Screenshot nur 10 Sekunden! ⚡

