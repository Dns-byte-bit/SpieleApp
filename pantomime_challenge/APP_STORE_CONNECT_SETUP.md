# 🍎 App Store Connect - Schritt-für-Schritt Setup

## ✅ **1. Apple Developer Account**

**Prüfe zuerst:**
- [ ] Hast du einen Apple Developer Account? (99€/Jahr)
- [ ] Wenn nein: https://developer.apple.com → "Enroll" → Account erstellen
- [ ] Team ID notieren (wird später benötigt)

**Login:**
- https://appstoreconnect.apple.com
- Mit deinem Apple Developer Account einloggen

---

## 📱 **2. App in App Store Connect erstellen**

### **2.1 Neue App erstellen**
1. In App Store Connect → **"Meine Apps"** → **"+"** → **"Neue App"**

2. **Pflichtfelder ausfüllen:**
   - **Plattform**: iOS
   - **Name**: "Panto" (oder "Pantomime Challenge" - max. 30 Zeichen)
   - **Primäre Sprache**: Deutsch
   - **Bundle ID**: 
     - Wähle eine vorhandene Bundle ID ODER
     - Erstelle neue: `com.deinname.panto` (muss mit Xcode übereinstimmen!)
   - **SKU**: `panto-001` (eindeutige ID, kann später nicht geändert werden)
   - **Benutzerzugriff**: "Vollzugriff" (wenn du alleine arbeitest)

3. **"Erstellen"** klicken

---

## 💰 **3. In-App-Purchase Produkte anlegen**

**⚠️ WICHTIG: Diese Produkt-IDs MÜSSEN exakt mit dem Code übereinstimmen!**

Deine App verwendet diese 3 Produkt-IDs:
- `pantomime_premium` (Lifetime Premium)
- `pantomime_plus_monthly` (Monatliches Abo)
- `trend_pack_weekly` (Trend-Pack, 7 Tage)

### **3.1 Produkt 1: Lifetime Premium (Non-Consumable)**

1. In deiner App → **"Features"** → **"In-App-Käufe"** → **"+"**

2. **Produkttyp wählen:**
   - **"Nicht verbrauchbar"** (Non-Consumable) auswählen

3. **Produktinformationen:**
   - **Referenzname**: "Panto Premium Lifetime"
   - **Produkt-ID**: `pantomime_premium` ⚠️ **GENAU so!**
   - **Klarsprache**: Deutsch

4. **Preis:**
   - **Preisstufe**: Tier 2 (€2,29) ODER Tier 3 (€2,99)
   - Empfehlung: **Tier 3 (€2,99)**

5. **Beschreibung ausfüllen:**
   - **Anzeigename**: "Panto Premium"
   - **Beschreibung**: 
     ```
     Erhalte lebenslangen Zugang zu allen Premium-Kategorien:
     • Promis
     • Filme & Serien
     • Abstrakt
     • Länder & Städte
     
     Kein Abo, kein Ablaufdatum - Premium für immer!
     ```

6. **"Speichern"** klicken

---

### **3.2 Produkt 2: Monatliches Abo (Subscription)**

1. **"+"** → **"Auto-Erneuerndes Abo"** (Auto-Renewable Subscription)

2. **Abogruppe erstellen:**
   - **Name der Abogruppe**: "Panto Premium Abos"
   - Erste Abostufe: **"Abostufe 1"** (Standard)

3. **Produktinformationen:**
   - **Referenzname**: "Panto Premium Monatsabo"
   - **Produkt-ID**: `pantomime_plus_monthly` ⚠️ **GENAU so!**
   - **Dauer**: 1 Monat

4. **Preis:**
   - **Preisstufe**: Tier 1 (€0,99) ODER Tier 2 (€1,99)
   - Empfehlung: **Tier 2 (€1,99/Monat)**

5. **Beschreibung:**
   - **Anzeigename**: "Panto Premium Monat"
   - **Beschreibung**: 
     ```
     Monatlicher Zugang zu allen Premium-Kategorien:
     • Promis
     • Filme & Serien
     • Abstrakt
     • Länder & Städte
     
     Erneuert sich automatisch monatlich. Jederzeit kündbar.
     ```

6. **Lokalisierungen** (optional):
   - Englisch: "Panto Premium Monthly"
   - Weitere Sprachen nach Bedarf

7. **"Speichern"** klicken

---

### **3.3 Produkt 3: Trend-Pack (Non-Consumable)**

1. **"+"** → **"Nicht verbrauchbar"** (Non-Consumable)

2. **Produktinformationen:**
   - **Referenzname**: "Panto Trend-Pack"
   - **Produkt-ID**: `trend_pack_weekly` ⚠️ **GENAU so!**

3. **Preis:**
   - **Preisstufe**: Tier 1 (€0,99)

4. **Beschreibung:**
   - **Anzeigename**: "Trend-Pack"
   - **Beschreibung**: 
     ```
     Erhalte 7 Tage Zugang zu allen Premium-Kategorien.
     Perfekt zum Ausprobieren!
     ```

5. **"Speichern"** klicken

---

### **3.4 Produkte aktivieren**

**Für JEDES Produkt:**
1. Produkt öffnen
2. Oben rechts: **"Submit for Review"** (falls du gleich einreichen willst)
   ODER
3. Produkt erstmal speichern und später aktivieren

**⚠️ WICHTIG:**
- Produkt-IDs müssen **EXAKT** mit deinem Code übereinstimmen
- Prüfe in `lib/services/premium_service.dart` Zeile 21-25

---

## 📝 **4. App-Informationen ausfüllen**

### **4.1 App Store Tab**

1. **App-Informationen:**
   - **Kategorie**: Primär: **"Spiele"** → **"Gesellschaftsspiele"**
   - **Sekundäre Kategorie** (optional): "Unterhaltung"
   - **Altersfreigabe**: 
     - Klicke "Bearbeiten"
     - Fragebogen ausfüllen
     - Ergebnis sollte sein: **4+** (keine Einschränkungen)

2. **Preis und Verfügbarkeit:**
   - **Preis**: Kostenlos
   - **Verfügbarkeit**: Alle Länder (oder nur DACH für Soft Launch)

---

### **4.2 Version 1.0.0 erstellen**

1. **"+"** neben "Version" → **"Neue Version erstellen"**

2. **Was ist neu in dieser Version:**
   ```
   🎭 Panto – das Partyspiel für die ganze Familie!
   
   • Pantomime-Spiel mit mehreren Modi
   • Charade-Master mit 5 verschiedenen Runden
   • Wavelength zum Raten zwischen Extremen
   • Team Battle Mode für 2-4 Teams
   • Premium-Kategorien für noch mehr Spaß
   • Offline spielbar – kein Internet nötig
   ```

3. **Marketing-URL** (optional):
   - Website oder Social Media Link

4. **Datenschutzrichtlinie URL** (PFLICHT):
   - Deine Datenschutzerklärung URL
   - Falls noch nicht vorhanden: erstellen (siehe RECHTLICHE_SICHERHEIT.md)

5. **Kontaktinformationen:**
   - **Support-URL**: Website oder E-Mail-Link
   - **E-Mail**: Deine Kontakt-E-Mail

6. **Anzeigename**: "Panto" (max. 30 Zeichen)

7. **Untertitel**: "Partyspiel für die ganze Familie" (max. 30 Zeichen)

---

### **4.3 Beschreibung schreiben**

**Kurze Beschreibung** (max. 80 Zeichen):
```
Pantomime-Spiele für die ganze Familie – offline spielbar!
```

**Beschreibung** (max. 4000 Zeichen):
```
🎭 Panto – das Partyspiel für deine nächste Party!

Panto ist die moderne Pantomime-App für alle, die Spaß am gemeinsamen Spielen haben. Ob auf Partys, beim Teambuilding oder gemütlich zuhause – mit Panto wird es nie langweilig!

🎮 SPIELMODI:

• Panto-Pantomime
Klassisches Pantomime-Spiel mit verschiedenen Kategorien

• Charade-Master
Ein Mix aus fünf verschiedenen Runden: Pantomime, Zeichnen, Geräusche und mehr

• Wavelength
Rate zwischen den Extremen – ein ganz neues Spielkonzept!

• Team Battle Mode
Spiele mit 2-4 Teams und bis zu 24 Spielern

✨ FEATURES:

✓ 10 verschiedene Kategorien mit Hunderten von Begriffen
✓ Premium-Kategorien: Promis, Filme & Serien, Abstrakt, Länder & Städte
✓ Konfigurierbare Timer (30-120 Sekunden)
✓ Punkte-System mit Awards
✓ Challenge Cards für extra Herausforderungen
✓ Dark & Light Mode
✓ Offline spielbar – kein Internet nötig
✓ Für die ganze Familie (ab 6 Jahren)

🎯 PERFEKT FÜR:

• Partys und Feiern
• Familienabende
• Teambuilding-Events
• Unterwegs im Zug oder Auto

💰 PREMIUM:

Erhalte Zugang zu allen Premium-Kategorien mit:
• Lifetime Premium (€2,99) – einmalig, für immer
• Monatsabo (€1,99/Monat) – monatlich kündbar
• Trend-Pack (€0,99) – 7 Tage zum Testen

Lade Panto jetzt herunter und starte deine nächste Partyspiel-Runde! 🎉
```

---

### **4.4 Keywords (Suchbegriffe)**

**Wichtig**: Nur die wichtigsten Keywords, max. 100 Zeichen gesamt!

```
pantomime, charade, spiel, party, familie, gesellschaftsspiel, wavelength, teambuilding, offline
```

**Tipps:**
- Trenne mit Komma, kein Leerzeichen
- Keine Markennamen
- Keine Wiederholungen

---

### **4.5 Screenshots**

**Pflicht-Screenshots (mindestens 3 pro Gerätegröße):**

1. **iPhone 6.7"** (iPhone 14 Pro Max):
   - Größe: **1290 x 2796 px**
   - Format: PNG oder JPEG
   - Mindestens 3 Screenshots

2. **iPhone 6.5"** (iPhone 11 Pro Max):
   - Größe: **1242 x 2688 px**
   - Mindestens 3 Screenshots

3. **iPhone 5.5"** (iPhone 8 Plus):
   - Größe: **1242 x 2208 px**
   - Mindestens 3 Screenshots

**Tipps für Screenshots:**
- Zeige die wichtigsten Features
- Erste 2 Screenshots sind am wichtigsten!
- Screenshot 1: Hauptmenü oder Spiel-Screen
- Screenshot 2: Charade-Master oder andere Modi
- Screenshot 3: Premium-Features oder Kategorien

**Screenshots erstellen:**
- Mit Simulator: `flutter run` → Screenshots machen
- Mit echtem Gerät: App installieren → Screenshots
- Tools: AppMockUp, Frame Magic (kostenlos)

---

### **4.6 App Preview Video (OPTIONAL aber empfohlen)**

- **Länge**: 15-30 Sekunden
- **Format**: MP4 oder MOV
- **Zeigt**: Hauptfeatures, Spielablauf
- **Dateigröße**: Max. 500 MB

**Nicht verfügbar?** Kein Problem, kann später hinzugefügt werden.

---

## 🏗️ **5. iOS Build erstellen und hochladen**

### **5.1 Xcode-Projekt prüfen**

1. **Bundle Identifier prüfen:**
   ```bash
   cd pantomime_challenge
   open ios/Runner.xcworkspace
   ```
   
2. In Xcode:
   - Projekt öffnen → Runner (oben links)
   - Tab "Signing & Capabilities"
   - **Bundle Identifier** muss mit App Store Connect übereinstimmen!
     - Beispiel: `com.deinname.panto`
   - **Team**: Dein Apple Developer Team auswählen

3. **Signing prüfen:**
   - **Automatically manage signing**: ✅ angehakt
   - **Team**: Dein Team ausgewählt

---

### **5.2 Release Build erstellen**

**In Terminal:**
```bash
cd pantomime_challenge
flutter clean
flutter pub get
flutter build ios --release
```

**Das kann ein paar Minuten dauern!**

---

### **5.3 Archive erstellen (in Xcode)**

1. **Xcode öffnen:**
   ```bash
   open ios/Runner.xcworkspace
   ```

2. **Gerät auswählen:**
   - Oben in Xcode: **"Any iOS Device (arm64)"** auswählen
   - NICHT Simulator!

3. **Archive erstellen:**
   - Menü: **Product** → **Archive**
   - Warte bis fertig (kann 5-10 Minuten dauern)

4. **Organizer öffnet sich automatisch:**
   - Falls nicht: **Window** → **Organizer**

---

### **5.4 Build hochladen**

1. Im **Organizer**:
   - Wähle dein neues Archive aus
   - Klicke **"Distribute App"**

2. **Verteilungsmethode:**
   - **"App Store Connect"** auswählen
   - **"Weiter"**

3. **Verteilungsoptionen:**
   - **"Upload"** auswählen
   - **"Weiter"**

4. **Distribution Options:**
   - ✅ **"Upload your app's symbols"** (für Crash Reports)
   - ✅ **"Manage Version and Build Number"** (optional)
   - **"Weiter"**

5. **App Thinning:**
   - **"All compatible device variants"**
   - **"Weiter"**

6. **Signing:**
   - **"Automatically manage signing"** (empfohlen)
   - **"Weiter"**

7. **Zusammenfassung:**
   - Prüfe alle Einstellungen
   - **"Upload"** klicken

8. **Warten:**
   - Upload kann 10-30 Minuten dauern
   - Zeige keinen Fortschritt? Prüfe in Xcode → Window → Organizer

---

### **5.5 Build in App Store Connect zuweisen**

1. **In App Store Connect:**
   - Gehe zu deiner App → **"Version 1.0.0"**
   - Scroll runter zu **"Build"**

2. **Build auswählen:**
   - Klicke **"+"** neben "Build"
   - Warte bis dein hochgeladener Build erscheint (kann 10-30 Minuten dauern!)
   - Wähle den Build aus
   - **"Fertig"** klicken

**⚠️ WICHTIG:**
- Build erscheint möglicherweise erst nach 10-30 Minuten
- Wenn nicht sichtbar: Seite neu laden, warten

---

## ✅ **6. Review einreichen**

### **6.1 Alles prüfen**

**Checkliste vor Einreichung:**
- [ ] App-Informationen vollständig
- [ ] Beschreibung geschrieben
- [ ] Screenshots hochgeladen (mindestens 3 pro Gerätegröße)
- [ ] Keywords eingegeben
- [ ] Datenschutzrichtlinie URL eingetragen
- [ ] Alle 3 In-App-Purchase Produkte erstellt und aktiviert
- [ ] Build hochgeladen und zugewiesen
- [ ] "Was ist neu" ausgefüllt
- [ ] Kontaktinformationen ausgefüllt

---

### **6.2 Für Review einreichen**

1. **Oben rechts auf der Versions-Seite:**
   - Klicke **"Zur Überprüfung einreichen"**

2. **Export-Compliance:**
   - Frage: "Verwendet deine App Verschlüsselung?"
   - **"Nein"** auswählen (normale Apps)
   - Falls ja: Compliance-Dokument ausfüllen

3. **Advertising Identifier:**
   - Falls keine Werbung: **"Nein"**
   - Falls Werbung: **"Ja"** und Details

4. **Content Rights:**
   - Bestätigen, dass du alle Rechte hast

5. **Einreichen:**
   - **"Zur Überprüfung einreichen"** klicken

---

### **6.3 Nach Einreichung**

**Status in App Store Connect:**
1. **"In Überprüfung"** (1-3 Tage)
2. **"In der Warteschlange"** → **"In Überprüfung"**
3. **"Ausstehend: Entwickler-Aktion"** (bei Problemen)
4. **"Zur Veröffentlichung bereit"** ✅
5. **"In App Store verfügbar"** 🎉

**Review-Zeit:**
- Normalerweise: **1-3 Tage**
- Manchmal: bis zu 7 Tage
- Bei Problemen: E-Mail mit Details

---

## 🎯 **7. TestFlight Beta-Testing (OPTIONAL)**

**Vor dem öffentlichen Launch testen?**

1. **In App Store Connect:**
   - Gehe zu **"TestFlight"** Tab

2. **Build für Testing:**
   - Dein hochgeladener Build erscheint hier
   - Wähle Build → **"Testgruppen hinzufügen"**

3. **Testgruppe erstellen:**
   - Name: "Beta-Tester"
   - **"+"** → Tester per E-Mail einladen
   - Max. 10.000 Tester

4. **Tester einladen:**
   - TestFlight-Link wird generiert
   - An Tester schicken
   - Sie laden TestFlight-App herunter
   - Installieren deine App als Beta

**Vorteil:**
- Echte Nutzer testen die App
- Feedback vor öffentlichem Launch
- Premium-Käufe können getestet werden

---

## 💡 **Häufige Probleme & Lösungen**

### **Problem: "Build erscheint nicht in App Store Connect"**
- **Lösung**: Warten (10-30 Minuten), Seite neu laden, Xcode Organizer prüfen

### **Problem: "Bundle Identifier stimmt nicht überein"**
- **Lösung**: In Xcode → Signing → Bundle ID ändern ODER in App Store Connect neue Bundle ID erstellen

### **Problem: "In-App-Purchase funktioniert nicht"**
- **Lösung**: Produkt-IDs prüfen (müssen EXAKT übereinstimmen!), Produkte müssen "Ready to Submit" Status haben

### **Problem: "Review wurde abgelehnt"**
- **Lösung**: E-Mail lesen, Probleme beheben, neue Version einreichen

---

## 📊 **8. Nach Veröffentlichung**

### **App ist live! 🎉**

1. **App Store Connect Analytics:**
   - Downloads
   - Umsätze
   - Reviews & Ratings

2. **Reviews beantworten:**
   - Wichtig für App Store Ranking
   - Höflich und professionell antworten

3. **Updates planen:**
   - Version erhöhen in `pubspec.yaml`
   - Neue Features hinzufügen
   - Bugs beheben

---

## ✅ **Zusammenfassung Checkliste**

- [ ] Apple Developer Account vorhanden
- [ ] App in App Store Connect erstellt
- [ ] 3 In-App-Purchase Produkte erstellt:
  - [ ] `pantomime_premium` (Lifetime)
  - [ ] `pantomime_plus_monthly` (Abo)
  - [ ] `trend_pack_weekly` (Trend-Pack)
- [ ] App-Informationen ausgefüllt
- [ ] Screenshots hochgeladen (mindestens 3 pro Gerätegröße)
- [ ] Beschreibung geschrieben
- [ ] Keywords eingegeben
- [ ] Datenschutzrichtlinie URL eingetragen
- [ ] Build erstellt und hochgeladen
- [ ] Build zugewiesen
- [ ] Für Review eingereicht

**Dann: Warten auf Review (1-3 Tage) → App ist live! 🚀**

