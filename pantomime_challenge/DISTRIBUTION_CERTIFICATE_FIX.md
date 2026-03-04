# 🔧 Distribution Certificate erstellen - Schnelle Lösung

## Das Problem:
Xcode kann kein Archive erstellen, weil kein Distribution Certificate vorhanden ist.

## ✅ Lösung: Distribution Certificate in Xcode erstellen

### Schritt 1: Xcode Preferences öffnen
1. In Xcode: **Xcode** → **Settings** (oder **Preferences** bei älteren Versionen)
2. Klicke auf den Tab **"Accounts"** (oben)

### Schritt 2: Apple ID hinzufügen/auswählen
1. Falls dein Apple Developer Account noch nicht hinzugefügt ist:
   - Klicke **"+"** (unten links)
   - Wähle **"Apple ID"**
   - Gib deine Apple ID ein (die für deinen Developer Account)
   - Klicke **"Sign In"**

2. Falls bereits vorhanden:
   - Wähle dein Apple ID aus der Liste

### Schritt 3: Distribution Certificate erstellen
1. Wähle dein Apple ID aus
2. Klicke auf **"Manage Certificates..."** (rechts)
3. Im neuen Fenster:
   - Klicke **"+"** (unten links)
   - Wähle **"Apple Distribution"**
   - Das Certificate wird automatisch erstellt und heruntergeladen

### Schritt 4: Zurück zu Xcode
1. Schließe das Certificates-Fenster
2. Gehe zurück zu deinem Projekt
3. Stelle sicher, dass **"Any iOS Device (arm64)"** ausgewählt ist
4. Versuche **Product** → **Archive** erneut

---

## Alternative: Manuell in App Store Connect

Falls das nicht funktioniert:

1. Gehe zu: https://developer.apple.com/account/resources/certificates/list
2. Login mit deinem Apple Developer Account
3. Klicke **"+"** (oben links)
4. Wähle **"Apple Distribution"** → **"Weiter"**
5. Folge den Anweisungen
6. Lade das Certificate herunter und doppelklicke es (wird automatisch zu Keychain hinzugefügt)
7. Versuche Archive erneut in Xcode

---

## Nach dem Certificate erstellen:

1. **In Xcode:**
   - Stelle sicher, dass **"Any iOS Device (arm64)"** ausgewählt ist
   - **Product** → **Archive**
   - Sollte jetzt funktionieren!

2. **Falls immer noch Fehler:**
   - Prüfe in Xcode → Runner → Signing & Capabilities
   - Team sollte "Denis Boztepe" sein
   - "Automatically manage signing" sollte angehakt sein

