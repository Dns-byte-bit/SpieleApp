# 🔧 Distribution Certificate erstellen - Schritt für Schritt

## Wo findest du Settings/Preferences?

### In Xcode:
1. **Oben in der Menüleiste** (ganz oben am Bildschirm):
   - Klicke auf **"Xcode"** (ganz links in der Menüleiste)
   - Im Dropdown-Menü findest du:
     - **"Settings..."** (neue Xcode-Versionen) ODER
     - **"Preferences..."** (ältere Xcode-Versionen)
   - **Tastenkürzel:** Drücke **⌘,** (Command + Komma)

2. **Alternativ:**
   - Drücke einfach **⌘,** (Command + Komma) - das öffnet Settings/Preferences direkt

---

## ✅ Schritt-für-Schritt Anleitung:

### Schritt 1: Settings öffnen
1. Klicke auf **"Xcode"** (oben links in der Menüleiste)
2. Wähle **"Settings..."** oder **"Preferences..."**
3. ODER drücke **⌘,**

### Schritt 2: Accounts-Tab
1. Im Settings-Fenster: Klicke auf den Tab **"Accounts"** (oben)

### Schritt 3: Apple ID prüfen/hinzufügen
1. **Falls dein Apple ID bereits da ist:**
   - Wähle es aus der Liste aus (links)
   - Gehe zu Schritt 4

2. **Falls dein Apple ID NICHT da ist:**
   - Klicke **"+"** (unten links)
   - Wähle **"Apple ID"**
   - Gib deine Apple ID ein (die für deinen Developer Account)
   - Klicke **"Sign In"**
   - Warte, bis es geladen ist

### Schritt 4: Certificates verwalten
1. Wähle dein Apple ID aus der Liste (links)
2. Rechts siehst du deine Team-Informationen
3. Klicke auf **"Manage Certificates..."** (rechts, unter dem Team)

### Schritt 5: Distribution Certificate erstellen
1. Im neuen Fenster siehst du deine vorhandenen Certificates
2. Klicke **"+"** (unten links im Fenster)
3. Wähle **"Apple Distribution"** aus der Liste
4. Das Certificate wird automatisch erstellt und heruntergeladen
5. Schließe das Fenster

### Schritt 6: Zurück zu Xcode
1. Schließe das Settings-Fenster
2. Gehe zurück zu deinem Projekt
3. Stelle sicher, dass **"Any iOS Device (arm64)"** ausgewählt ist
4. Versuche **Product** → **Archive** erneut

---

## 🎯 Wichtig:

- **"Apple Distribution"** ist für App Store Distribution
- **"Apple Development"** ist nur für Testing auf Geräten (brauchst du nicht!)
- Das Certificate wird automatisch zu deinem Keychain hinzugefügt

---

## ❓ Falls du Probleme hast:

**Problem:** "Manage Certificates" Button ist ausgegraut
- **Lösung:** Stelle sicher, dass du ein Apple Developer Account hast (99€/Jahr)

**Problem:** "Apple Distribution" ist nicht in der Liste
- **Lösung:** Du musst einen Apple Developer Account haben (nicht nur ein kostenloses Apple ID)

**Problem:** Certificate wird nicht erstellt
- **Lösung:** Prüfe deine Internet-Verbindung und versuche es erneut

