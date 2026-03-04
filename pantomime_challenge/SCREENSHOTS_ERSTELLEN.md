# 📸 Screenshots für App Store Connect erstellen

## 🎯 Was du brauchst

Du musst **mindestens 3 Screenshots** für **iPhone 6.5" Display** (1242 x 2688 px) hochladen.

## 🚀 Methode 1: Mit iOS Simulator (EMPFOHLEN)

### Schritt 1: Simulator starten

```bash
cd /Users/denisboztepe/Downloads/SpieleApp/pantomime_challenge

# Simulator öffnen
open -a Simulator

# ODER: App direkt im Simulator starten
flutter run -d "iPhone 16 Plus"
```

### Schritt 2: App im Simulator öffnen

1. Warte, bis die App im Simulator läuft
2. Navigiere zu den wichtigsten Screens:
   - **Screenshot 1**: Hauptmenü / Spielmodus-Auswahl
   - **Screenshot 2**: Aktives Spiel (z.B. Charade-Master)
   - **Screenshot 3**: Kategorien-Auswahl oder Premium-Features

### Schritt 3: Screenshots machen

**Im Simulator:**
- **Menü**: `Device` → `Screenshot` (oder `Cmd + S`)
- Screenshots werden automatisch auf dem Desktop gespeichert
- ODER: `File` → `Save Screen` → Speicherort wählen

**Wichtig**: 
- Simulator auf **iPhone 11 Pro Max** oder **iPhone 14 Pro Max** Größe stellen
- Oder: Nach dem Screenshot auf die richtige Größe zuschneiden

### Schritt 4: Screenshots auf richtige Größe bringen

**Option A: Automatisch mit Simulator**
- Simulator auf iPhone 11 Pro Max stellen → Screenshots sind automatisch 1242 x 2688 px

**Option B: Manuell zuschneiden**
- Öffne Screenshots in Preview (macOS)
- `Tools` → `Adjust Size`
- Stelle ein: **1242 x 2688 px**
- Speichern als PNG

**Option C: Online-Tool**
- https://www.iloveimg.com/resize-image
- Upload Screenshot → Größe: 1242 x 2688 px → Download

---

## 📱 Methode 2: Mit echtem iPhone

### Schritt 1: App auf iPhone installieren

```bash
flutter run -d "00008110-000A54423C09801E"
```

### Schritt 2: Screenshots auf iPhone machen

- **iPhone X oder neuer**: `Seitentaste + Lauter-Taste` gleichzeitig drücken
- Screenshots werden in Fotos gespeichert

### Schritt 3: Screenshots auf Mac übertragen

- AirDrop: Screenshots vom iPhone zum Mac senden
- ODER: iPhone mit Mac verbinden → Fotos importieren

### Schritt 4: Größe anpassen

- Screenshots sind meist zu groß → auf 1242 x 2688 px zuschneiden
- Siehe Methode 1, Schritt 4

---

## 🎨 Welche Screenshots solltest du machen?

### **Screenshot 1: Hauptmenü** (WICHTIG!)
- Zeigt alle Spielmodi
- Erste Impression der App
- Sollte am ansprechendsten sein!

### **Screenshot 2: Aktives Spiel**
- Charade-Master oder Pantomime-Spiel
- Zeigt, wie das Spiel funktioniert
- Timer, Punkte, etc. sichtbar

### **Screenshot 3: Features**
- Kategorien-Auswahl
- ODER Premium-Features
- ODER Team-Battle-Mode

**Tipp**: Die ersten 3 Screenshots sind am wichtigsten für die App Store Seite!

---

## 📤 Screenshots in App Store Connect hochladen

### Schritt 1: Zur Screenshot-Seite gehen

1. In App Store Connect → deine App "Panto"
2. **"iOS-App Version 1.0"** öffnen
3. Scroll runter zu **"Vorschauen und Screenshots"**
4. Stelle sicher, dass **"iPhone"** Tab ausgewählt ist

### Schritt 2: Screenshots hochladen

1. **Dateien auswählen**:
   - Klicke auf **"Datei auswählen"** oder
   - Ziehe Screenshots in den Upload-Bereich

2. **Reihenfolge festlegen**:
   - Die erste Datei wird als Screenshot 1 verwendet
   - Wichtigste Screenshots zuerst!

3. **Warten**:
   - Upload kann ein paar Sekunden dauern
   - Status: "0 von 3 App-Vorschauen | X von 10 Screenshots"

### Schritt 3: Prüfen

- Screenshots sollten korrekt angezeigt werden
- Falls nicht: Löschen und erneut hochladen

---

## ✅ Checkliste

- [ ] Mindestens 3 Screenshots erstellt
- [ ] Alle Screenshots sind **1242 x 2688 px** (iPhone 6.5")
- [ ] Screenshot 1: Hauptmenü
- [ ] Screenshot 2: Aktives Spiel
- [ ] Screenshot 3: Features/Kategorien
- [ ] Screenshots in App Store Connect hochgeladen
- [ ] Status zeigt: "0 von 3 App-Vorschauen | 3+ von 10 Screenshots"

---

## 🚨 Häufige Probleme

### Problem: "Screenshot zu groß/zu klein"
- **Lösung**: Screenshot auf exakt 1242 x 2688 px zuschneiden
- Tool: Preview (macOS) oder Online-Tool

### Problem: "Screenshot wird nicht akzeptiert"
- **Lösung**: Format muss PNG oder JPEG sein
- Prüfe, ob Datei korrupt ist

### Problem: "Simulator zeigt falsche Größe"
- **Lösung**: Simulator-Größe ändern
- `Window` → `Physical Size` oder Gerät wechseln

---

## 🎬 Nächste Schritte

Nachdem du die Screenshots hochgeladen hast:

1. ✅ **Beschreibung** ausfüllen (falls noch nicht geschehen)
2. ✅ **Keywords** eingeben
3. ✅ **Datenschutzrichtlinie URL** eintragen
4. ✅ **In-App-Purchase Produkte** erstellen (falls noch nicht geschehen)
5. ✅ **Build hochladen** (siehe APP_STORE_CONNECT_SETUP.md, Abschnitt 5)
6. ✅ **Für Review einreichen**

**Viel Erfolg! 🚀**

