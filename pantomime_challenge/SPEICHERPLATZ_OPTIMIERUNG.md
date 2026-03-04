# 💾 Speicherplatz-Optimierung - Anleitung

## ✅ Bereits gelöscht (ca. 310 MB freigegeben)

1. **build/** Ordner (213 MB) ✅
   - Flutter Build-Artefakte
   - Kann mit `flutter build` neu erstellt werden

2. **.dart_tool/** Ordner (97 MB) ✅
   - Dart-Tooling Cache
   - Wird bei `flutter pub get` neu erstellt

3. **.DS_Store** Dateien ✅
   - macOS System-Dateien
   - Nicht benötigt für das Projekt

---

## 📦 Weitere Optionen (optional)

### iOS Pods (76 MB)
**Achtung:** Nur löschen, wenn du die Pods neu installieren kannst!

```bash
cd ios
rm -rf Pods
pod install
```

### Xcode DerivedData (bereits leer)
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData
```

### Flutter Cache (falls vorhanden)
```bash
flutter clean
```

---

## 🔄 Wiederherstellung

Falls du die gelöschten Dateien wieder brauchst:

1. **Build-Ordner neu erstellen:**
   ```bash
   flutter build ios
   # oder
   flutter build android
   ```

2. **.dart_tool neu erstellen:**
   ```bash
   flutter pub get
   ```

3. **iOS Pods neu installieren:**
   ```bash
   cd ios
   pod install
   ```

---

## 💡 Tipps für die Zukunft

### Regelmäßig aufräumen:
```bash
# Build-Artefakte löschen
flutter clean

# Xcode Cache löschen
rm -rf ~/Library/Developer/Xcode/DerivedData

# .DS_Store Dateien entfernen
find . -name ".DS_Store" -delete
```

### .gitignore prüfen:
Stelle sicher, dass diese Ordner in `.gitignore` sind:
- `build/`
- `.dart_tool/`
- `ios/Pods/`
- `.DS_Store`

---

## 📊 Aktueller Speicherplatz

Nach der Bereinigung sollte das Projekt deutlich kleiner sein. Die wichtigsten Dateien bleiben erhalten:
- ✅ Source Code (`lib/`)
- ✅ Assets (`assets/`)
- ✅ Konfiguration (`pubspec.yaml`, etc.)
- ✅ Dokumentation (`.md` Dateien)

**Gespart:** ~310 MB

