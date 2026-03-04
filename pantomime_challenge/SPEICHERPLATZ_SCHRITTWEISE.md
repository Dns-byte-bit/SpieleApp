# 💾 Schrittweise Bereinigung - Sicher & Flexibel

## 🎯 Deine Situation
- Du testest gerne auf iPhone & Simulator
- Du weißt nicht, ob du das weiterhin brauchst
- Du möchtest Speicherplatz sparen, aber flexibel bleiben

## ✅ LÖSUNG: Schrittweise Bereinigung

### Schritt 1: NUR Caches löschen (1,4 GB) - 100% SICHER
**Das kannst du sofort machen:**
- Werden beim nächsten App-Start automatisch neu erstellt
- Keine Auswirkungen auf iPhone oder Simulator
- Apps funktionieren normal

```bash
rm -rf ~/Library/Caches/*
```

**Gespart: 1,4 GB** ✅

---

### Schritt 2: NUR Logs löschen (3,3 MB) - 100% SICHER
**Das kannst du sofort machen:**
- Werden automatisch neu erstellt
- Keine Auswirkungen

```bash
rm -rf ~/Library/Logs/*
```

**Gespart: 3,3 MB** ✅

---

### Schritt 3: Alte iOS-Versionen löschen (optional)
**Statt alles zu löschen, nur alte Versionen:**

#### iOS DeviceSupport - Alte Versionen behalten
- **iOS 17.x behalten** (aktuell)
- **iOS 16.x behalten** (falls du noch Geräte hast)
- **iOS 15.x und älter löschen** (nicht mehr gebraucht)

#### Simulator - Alte Geräte löschen
- **Neueste iOS-Version behalten** (z.B. iOS 17.2)
- **Alte iOS-Versionen löschen** (iOS 15, iOS 16, etc.)

**So machst du es:**
1. Öffne Xcode
2. Window → Devices and Simulators
3. Simulators-Tab
4. Lösche alte Simulatoren (Rechtsklick → Delete)
5. Behalte nur 1-2 aktuelle Simulatoren

**Gespart: ~2-3 GB** (statt 7 GB alles)

---

## 🎯 EMPFOHLENE STRATEGIE

### Jetzt sofort (100% sicher):
1. ✅ Caches löschen (1,4 GB)
2. ✅ Logs löschen (3,3 MB)
3. ✅ Alte Simulatoren in Xcode löschen (2-3 GB)

**Gesamt: ~3-4 GB gespart, alles funktioniert weiter!**

### Später (wenn du mehr Platz brauchst):
- iOS DeviceSupport löschen (wird beim iPhone-Anschluss neu geladen)
- Alle Simulatoren löschen (kannst du in Xcode neu erstellen)

---

## 💡 PRAKTISCHER TIPP

### Behalte nur das, was du wirklich brauchst:

**Für iPhone-Testing:**
- iOS DeviceSupport wird automatisch neu geladen, wenn du dein iPhone anschließt
- Dauert 1-2 Minuten beim ersten Mal
- Danach funktioniert alles normal

**Für Simulator-Testing:**
- Behalte nur 1-2 aktuelle Simulatoren
- Lösche alte iOS-Versionen
- Du kannst jederzeit neue erstellen (5-10 Minuten)

---

## 🔄 WAS PASSIERT BEIM LÖSCHEN?

### iOS DeviceSupport löschen:
1. Du löschst die Dateien
2. Beim nächsten iPhone-Anschluss:
   - Xcode erkennt dein iPhone
   - Lädt automatisch die benötigten Dateien herunter
   - Dauert 1-2 Minuten
   - Danach funktioniert alles wie vorher

### Simulator löschen:
1. Du löschst die Simulatoren
2. Wenn du einen brauchst:
   - Xcode → Window → Devices and Simulators
   - "+" klicken
   - Neuen Simulator erstellen (5-10 Minuten)
   - Danach funktioniert alles wie vorher

**Alles wird automatisch neu erstellt!** ✅

---

## 📊 EMPFOHLENE REIHENFOLGE

### Phase 1: Sofort (3-4 GB)
- ✅ Caches löschen
- ✅ Logs löschen  
- ✅ Alte Simulatoren in Xcode löschen

### Phase 2: Bei Bedarf (weitere 3-4 GB)
- iOS DeviceSupport löschen (wird neu geladen)
- Alle Simulatoren löschen (kannst du neu erstellen)

### Phase 3: Nur wenn nötig (weitere 7 GB)
- Alles löschen (wird alles neu erstellt, wenn nötig)

---

## 🎯 MEINE EMPFEHLUNG FÜR DICH

**Mach jetzt:**
1. Caches löschen (1,4 GB) - 100% sicher
2. Logs löschen (3,3 MB) - 100% sicher
3. In Xcode alte Simulatoren löschen (2-3 GB) - einfach rückgängig

**Gespart: ~3-4 GB, alles funktioniert weiter!**

**Später, wenn du mehr Platz brauchst:**
- iOS DeviceSupport löschen (wird beim iPhone-Anschluss neu geladen)
- Alle Simulatoren löschen (kannst du in Xcode neu erstellen)

**So bleibst du flexibel und sparst trotzdem Platz!** 🎯

---

## ❓ FRAGEN?

**Q: Was wenn ich morgen mein iPhone anschließe?**
A: Xcode lädt automatisch die Dateien neu (1-2 Minuten)

**Q: Was wenn ich einen Simulator brauche?**
A: Du erstellst einen neuen in Xcode (5-10 Minuten)

**Q: Kann ich das rückgängig machen?**
A: Nicht direkt, aber alles wird automatisch neu erstellt

**Q: Verliere ich etwas?**
A: Nein, nur temporäre Dateien. Alles wird neu erstellt.

---

**Fazit: Starte mit Phase 1 (3-4 GB), dann siehst du, ob du mehr brauchst! 🚀**

