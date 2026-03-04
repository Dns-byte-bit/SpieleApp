# 💾 System-Speicherplatz bereinigen - Schritt für Schritt

## 🎯 Deine aktuelle Situation
- **Verwendet:** 119,22 GB von 121,02 GB (98% voll!)
- **Systemdaten:** 46,19 GB ⚠️ (sehr viel!)
- **Entwicklung:** 7,09 GB
- **Apps:** 27,61 GB

---

## 🚀 SCHNELLE BEREINIGUNG (Sofort ~8 GB frei)

### 1. Xcode iOS DeviceSupport löschen (3,7 GB)
**Sicher zu löschen** - wird bei Bedarf neu heruntergeladen

```bash
rm -rf ~/Library/Developer/Xcode/iOS\ DeviceSupport/*
```

### 2. iOS Simulator löschen (3,3 GB)
**Sicher zu löschen** - kann neu installiert werden

```bash
rm -rf ~/Library/Developer/CoreSimulator/*
```

### 3. System-Caches löschen (1,4 GB)
**Sicher zu löschen** - werden automatisch neu erstellt

```bash
rm -rf ~/Library/Caches/*
```

**Gespart: ~8,4 GB**

---

## 📦 WEITERE BEREINIGUNGEN

### 4. Xcode Archives löschen (falls vorhanden)
**Achtung:** Nur löschen, wenn du die Archives nicht mehr brauchst!

```bash
rm -rf ~/Library/Developer/Xcode/Archives/*
```

### 5. Downloads-Ordner aufräumen (11 GB!)
**Prüfe, was du brauchst:**

```bash
# Öffne Downloads-Ordner
open ~/Downloads

# Lösche alte Dateien, die du nicht mehr brauchst
# (Installations-Dateien, alte Screenshots, etc.)
```

### 6. Papierkorb leeren
```bash
# Im Finder: Rechtsklick auf Papierkorb → "Papierkorb leeren"
# Oder Terminal:
rm -rf ~/.Trash/*
```

### 7. Alte Logs löschen
```bash
rm -rf ~/Library/Logs/*
```

---

## 🔧 SYSTEMDATEN REDUZIEREN (46 GB → weniger)

### Option A: macOS Storage Management Tool
1. **Systemeinstellungen** → **Allgemein** → **Speicher**
2. Klicke auf **"Empfehlungen"** (rechts)
3. Folge den Empfehlungen:
   - **iCloud-Optimierung aktivieren**
   - **Papierkorb automatisch leeren**
   - **Alte Dateien in iCloud verschieben**

### Option B: Terminal-Bereinigung

#### Time Machine Snapshots löschen (falls vorhanden)
```bash
# Prüfe Snapshots
tmutil listlocalsnapshots /

# Lösche alte Snapshots (Vorsicht: nur wenn Time Machine aktiv ist!)
# tmutil deletelocalsnapshots [Datum]
```

#### Docker/Container löschen (falls installiert)
```bash
# Docker Images löschen
docker system prune -a --volumes
```

#### Node.js Cache (falls vorhanden)
```bash
npm cache clean --force
```

#### Homebrew Cache (falls Homebrew installiert)
```bash
brew cleanup --prune=all
```

---

## 📱 ENTWICKLUNG ORDNER REDUZIEREN (7 GB)

### Flutter Cache
```bash
flutter clean
rm -rf ~/.pub-cache
```

### Xcode DerivedData (bereits leer)
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData
```

### Android SDK Cache (falls vorhanden)
```bash
# Android Studio Cache
rm -rf ~/Library/Caches/Google/AndroidStudio*
```

---

## 🎯 AUTOMATISCHE BEREINIGUNG EINRICHTEN

### CleanMyMac oder ähnliche Tools
- **CleanMyMac X** (kostenpflichtig, aber sehr effektiv)
- **OnyX** (kostenlos, macOS Wartung)
- **DaisyDisk** (Visualisierung des Speichers)

### macOS eigene Tools nutzen
1. **Speicher optimieren:**
   - Systemeinstellungen → Allgemein → Speicher → Empfehlungen
   - **"iCloud Drive optimieren"** aktivieren
   - **"Papierkorb automatisch leeren"** aktivieren

2. **Reduzierte Transparenz:**
   - Systemeinstellungen → Bedienungshilfen → Display
   - **"Transparenz reduzieren"** aktivieren (spart etwas Speicher)

---

## ⚠️ WICHTIGE WARNUNGEN

### ❌ NICHT löschen:
- `~/Library/Application Support/` (wichtig für Apps)
- `~/Library/Preferences/` (App-Einstellungen)
- `~/Library/Containers/` (App-Daten)
- System-Ordner außerhalb von `~/Library/`

### ✅ SICHER zu löschen:
- `~/Library/Caches/` (werden neu erstellt)
- `~/Library/Developer/Xcode/iOS DeviceSupport/` (wird neu heruntergeladen)
- `~/Library/Developer/CoreSimulator/` (kann neu installiert werden)
- `~/Library/Logs/` (werden neu erstellt)
- `~/.Trash/` (Papierkorb)

---

## 📊 ERWARTETE ERGEBNISSE

Nach der Bereinigung solltest du haben:
- **Systemdaten:** ~35-40 GB (statt 46 GB)
- **Entwicklung:** ~3-4 GB (statt 7 GB)
- **Gesamt gespart:** ~10-15 GB

**Neuer Status:** ~105-110 GB verwendet (statt 119 GB)

---

## 🔄 WIE OFT BEREINIGEN?

### Wöchentlich:
- Downloads-Ordner aufräumen
- Papierkorb leeren

### Monatlich:
- Xcode DeviceSupport löschen
- iOS Simulator löschen (wenn nicht gebraucht)
- Caches löschen

### Bei Bedarf:
- Systemdaten prüfen (wenn >40 GB)
- Alte Archives löschen
- Große Dateien finden und löschen

---

## 🛠️ HILFREICHE BEFEHLE

### Größte Dateien finden:
```bash
# Top 20 größte Dateien
find ~ -type f -size +100M -exec ls -lh {} \; 2>/dev/null | sort -k5 -hr | head -20
```

### Größte Ordner finden:
```bash
# Top 20 größte Ordner
du -sh ~/* 2>/dev/null | sort -hr | head -20
```

### Speicherplatz prüfen:
```bash
df -h
```

---

## 💡 TIPPS FÜR DIE ZUKUNFT

1. **iCloud Drive optimieren:** Alte Dateien automatisch in iCloud verschieben
2. **Downloads regelmäßig aufräumen:** Alte Installations-Dateien löschen
3. **Xcode regelmäßig bereinigen:** DeviceSupport und Simulator löschen
4. **Große Dateien vermeiden:** Videos, große Projekte extern speichern
5. **Time Machine Snapshots prüfen:** Können viel Platz belegen

---

## 🚨 FALLS IMMER NOCH ZU WENIG PLATZ

### Extreme Maßnahmen (nur wenn nötig):
1. **Alte Apps deinstallieren** (27 GB Apps)
2. **Dokumente in iCloud verschieben** (17 GB Dokumente)
3. **Externe Festplatte nutzen** für große Projekte
4. **macOS neu installieren** (letzte Option!)

---

**Viel Erfolg beim Aufräumen! 🧹**

