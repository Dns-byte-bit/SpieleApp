# 🔧 "Conflicting Provisioning Settings" Problem lösen

## Das Problem:
Xcode zeigt: "Runner has conflicting provisioning settings"

Das passiert, weil Xcode versucht, automatisches Signing zu verwenden, aber die Einstellungen widersprechen sich.

## ✅ Lösung: Signing manuell konfigurieren

### Schritt 1: In Xcode

1. **Gehe zu:** Runner → Signing & Capabilities

2. **Für "Release" und "Profile":**
   - **DEAKTIVIERE** "Automatically manage signing" (Haken entfernen)
   - Wähle manuell:
     - **Signing Certificate:** "Apple Distribution"
     - **Provisioning Profile:** Lass es leer ODER wähle ein vorhandenes Distribution-Profil

3. **Für "Debug":**
   - Lass "Automatically manage signing" aktiviert (für Testing)

### Schritt 2: Xcode neu laden

1. **Schließe Xcode komplett**
2. **Öffne es wieder:**
   ```bash
   open ios/Runner.xcworkspace
   ```

### Schritt 3: Archive versuchen

1. Stelle sicher, dass **"Any iOS Device (arm64)"** ausgewählt ist
2. **Product** → **Archive**

---

## Alternative: Alles auf Automatic lassen

Falls das nicht funktioniert:

1. **In Xcode:**
   - Runner → Signing & Capabilities
   - Für **ALLE** Konfigurationen (Debug, Release, Profile):
     - ✅ "Automatically manage signing" aktivieren
     - Team: "Denis Boztepe" auswählen

2. **Ignoriere die Fehler** in "Signing & Capabilities"
   - Diese Fehler sind für Development
   - Beim Archive verwendet Xcode automatisch Distribution

3. **Versuche direkt Archive:**
   - Product → Archive
   - Xcode sollte automatisch das richtige Certificate verwenden

---

## 💡 Wichtig:

- Die Fehler in "Signing & Capabilities" sind für **Development/Testing**
- Für **Archive/App Store** verwendet Xcode automatisch **Distribution**
- Versuche trotzdem Archive zu erstellen!

