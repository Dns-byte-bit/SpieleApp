# 🚀 App Store & Google Play Store - Vollständiger Launch Guide

## 📱 **1. APP STORE CONNECT (iOS)**

### **1.1 Account Setup**
1. **App Store Connect Account erstellen**: https://appstoreconnect.apple.com
   - Apple Developer Account (99€/Jahr) erforderlich
   - Team ID: `9N4Z5FCBK6` (bereits vorhanden)

### **1.2 App anmelden**
1. **Neue App erstellen**:
   - Bundle ID: `com.pantomimechallenge.app` (muss in Xcode übereinstimmen)
   - App Name: "Pantomime Challenge"
   - Primäre Sprache: Deutsch

2. **App-Informationen ausfüllen**:
   - **Beschreibung (kurz)**: "Lustige Pantomime-Spiele für die ganze Familie"
   - **Beschreibung (lang)**: Erstelle eine ausführliche Beschreibung mit Features
   - **Keywords**: pantomime, charade, spiel, party, familie, gesellschaftsspiel
   - **Kategorie**: Spiele > Gesellschaftsspiele
   - **Altersfreigabe**: 4+ (keine Einschränkungen)

3. **Screenshots erstellen** (erforderlich):
   - **iPhone 6.7"** (iPhone 14 Pro Max): 1290 x 2796 px
   - **iPhone 6.5"** (iPhone 11 Pro Max): 1242 x 2688 px
   - **iPhone 5.5"** (iPhone 8 Plus): 1242 x 2208 px
   - Mindestens 3 Screenshots pro Gerätegröße

4. **App Preview Video** (optional aber empfohlen):
   - 15-30 Sekunden Video
   - Zeigt Hauptfeatures der App
   - Dateiformat: MP4

### **1.3 In-App-Purchase (IAP) einrichten**

1. **In App Store Connect**:
   - Gehe zu: Features → In-App-Purchases
   - Klicke auf "+" → **"Non-Consumable"** wählen
   - Produkt-ID: `pantomime_premium` (muss mit Code übereinstimmen!)
   - Preis: €2,99 (oder $2.99 für US Store)

2. **Produktdetails ausfüllen**:
   - **Name**: "Pantomime Challenge Premium"
   - **Beschreibung**: "Erhalte Zugang zu allen Premium-Kategorien: Promis, Filme & Serien, Abstrakt, Länder & Städte"
   - **Screenshot** (optional): Zeigt die Premium-Features

3. **Review-Informationen**:
   - Gib einen Test-Account an (falls Review benötigt)
   - Erkläre die Premium-Features

### **1.4 Build hochladen**

1. **Release Build erstellen**:
```bash
cd pantomime_challenge
flutter build ios --release
```

2. **Xcode öffnen**:
```bash
open ios/Runner.xcworkspace
```

3. **In Xcode**:
   - Product → Archive (wählt automatisch Release-Build)
   - Warte bis Archive fertig ist
   - Klicke "Distribute App"
   - Wähle "App Store Connect"
   - Folge den Anweisungen zum Hochladen

4. **In App Store Connect**:
   - Gehe zu: TestFlight (für Beta-Testing)
   - Oder direkt: App-Versionen → Version hinzufügen
   - Version: `1.0.0`
   - Build-Nummer: Wähle den hochgeladenen Build

### **1.5 Submission**
1. **Alle Informationen vervollständigen**:
   - Screenshots ✓
   - Beschreibung ✓
   - IAP-Produkt aktiviert ✓
   - Build zugewiesen ✓

2. **Review einreichen**:
   - Klicke "Zur Überprüfung einreichen"
   - Review dauert normalerweise **1-3 Tage**

### **1.6 Geld erhalten (IAP)**
- **Apple behält 30%** (bis 1 Million $ Umsatz/Jahr, danach 15%)
- Du erhältst **70% des Verkaufspreises**
- Bei €2,99 → Du erhältst **€2,09 pro Verkauf**
- **Auszahlung**: Monatlich, wenn mindestens €10 auf dem Account sind
- **Zahlungsmethode**: Banküberweisung (muss in App Store Connect eingerichtet werden)

---

## 🤖 **2. GOOGLE PLAY CONSOLE (Android)**

### **2.1 Account Setup**
1. **Google Play Console**: https://play.google.com/console
   - Einmalige Gebühr: **$25** (lebenslang)
   - Google Account erforderlich

### **2.2 App erstellen**
1. **Neue App erstellen**:
   - App-Name: "Pantomime Challenge"
   - Standardsprache: Deutsch
   - App oder Spiel: **Spiel**
   - Kostenlos oder kostenpflichtig: **Kostenlos**

2. **Store-Presence**:
   - **Kurze Beschreibung**: "Lustige Pantomime-Spiele für die ganze Familie"
   - **Vollständige Beschreibung**: Ausführliche Beschreibung mit Features
   - **App-Icon**: 512 x 512 px
   - **Feature Graphic**: 1024 x 500 px (oben im Store sichtbar)
   - **Screenshots**:
     - Telefon: Mindestens 2, max 8 (min 320px hoch, max 3840px)
     - 7-Zoll-Tablet: Optional (min 600px breit)
     - 10-Zoll-Tablet: Optional (min 1200px breit)

3. **Content Rating**:
   - Fragebogen ausfüllen
   - Wähle: "Spiele > Gesellschaftsspiele"
   - Rating: **PEGI 3** oder **USK 0** (keine Einschränkungen)

### **2.3 In-App-Product (IAP) einrichten**

1. **In Google Play Console**:
   - Gehe zu: Monetarisierung → Produkte → In-App-Products
   - Klicke "Produkt erstellen"

2. **Produkt erstellen**:
   - Produkt-ID: `pantomime_premium` (muss mit Code übereinstimmen!)
   - **Typ**: "Dauerhaft" (Non-Consumable)
   - **Name**: "Pantomime Challenge Premium"
   - **Beschreibung**: "Erhalte Zugang zu allen Premium-Kategorien"
   - **Aktivitätsstatus**: Aktiv

3. **Preise festlegen**:
   - Standardpreis: €2,99
   - Länderspezifische Preise können angepasst werden
   - Google passt automatisch Währung für verschiedene Länder an

### **2.4 App Bundle hochladen**

1. **Release Build erstellen**:
```bash
cd pantomime_challenge
flutter build appbundle --release
```
Der Build befindet sich in: `build/app/outputs/bundle/release/app-release.aab`

2. **In Google Play Console**:
   - Gehe zu: Produktion → Neues Release erstellen
   - Lade das `.aab` File hoch
   - **Versionsnummer**: 1 (Version Code), 1.0.0 (Version Name)
   - **Versionshinweise**: "Initial Release"

3. **Internal Testing** (empfohlen):
   - Erstelle eine Test-Gruppe
   - Lade Build hoch
   - Füge Test-Email-Adressen hinzu
   - Teste auf echten Geräten

4. **Production Release**:
   - Nach erfolgreichem Testing
   - Klicke "Review" → "Start Rollout"
   - **Rollout**: Sofort oder schrittweise (z.B. 20% → 50% → 100%)

### **2.5 Submission**
- Review dauert normalerweise **1-7 Tage**
- Bei Problemen erhältst du eine E-Mail

### **2.6 Geld erhalten (IAP)**
- **Google behält 30%** (bis 1 Million $ Umsatz/Jahr, danach 15%)
- Du erhältst **70% des Verkaufspreises**
- Bei €2,99 → Du erhältst **€2,09 pro Verkauf**
- **Auszahlung**: Monatlich, wenn mindestens €1 auf dem Account sind
- **Zahlungsmethode**: Bankkonto oder AdSense-Konto (muss in Play Console eingerichtet werden)

---

## 🔄 **3. UPDATES EINREICHEN**

### **iOS (App Store Connect)**
1. **Version erhöhen in pubspec.yaml**:
```yaml
version: 1.0.1+2  # 1.0.1 = Version Name, 2 = Build Number
```

2. **Neuen Build erstellen**:
```bash
flutter build ios --release
```

3. **In Xcode**: Archive → Distribute → App Store Connect hochladen

4. **In App Store Connect**:
   - Gehe zu: App-Versionen → Version `1.0.1`
   - "Version hinzufügen"
   - Neuen Build zuweisen
   - **Versionshinweise**: Beschreibe die Änderungen
   - Einreichen für Review

### **Android (Google Play Console)**
1. **Version erhöhen in pubspec.yaml**:
```yaml
version: 1.0.1+2  # Version Name + Version Code
```

2. **Neuen Build erstellen**:
```bash
flutter build appbundle --release
```

3. **In Google Play Console**:
   - Gehe zu: Produktion → Neues Release
   - Version: 2 (Version Code muss höher sein!)
   - `.aab` hochladen
   - **Versionshinweise**: Was ist neu?
   - Review → Start Rollout

### **Wichtige Regeln**:
- **Version Code muss immer höher sein!** (1 → 2 → 3 → ...)
- **Version Name kann gleich bleiben** (1.0.0), aber Code muss steigen
- Updates werden **automatisch** an Nutzer ausgeliefert (wenn Auto-Update aktiviert ist)

---

## 💰 **4. ZAHLUNGEN & AUSZAHLUNGEN**

### **Apple App Store**
1. **Steuerinformationen**:
   - Gehe zu: Agreements, Tax, and Banking
   - **Steuerinformationen** ausfüllen (IRS Form für US oder andere Länder)
   - **Bankkonto** hinzufügen (IBAN, BIC, etc.)

2. **Zahlungen**:
   - **Auszahlung**: Monatlich
   - **Minimum**: €10 auf dem Account
   - **Zahlungsdatum**: Etwa am 15. des Monats für Vormonat
   - **Zahlungsmethode**: Banküberweisung (SEPA für EU)

### **Google Play Console**
1. **Zahlungsinformationen**:
   - Gehe zu: Zahlungen → Zahlungsmethoden
   - **Steuerinformationen** ausfüllen
   - **Bankkonto** hinzufügen (für SEPA: IBAN, BIC)

2. **Zahlungen**:
   - **Auszahlung**: Monatlich
   - **Minimum**: €1 auf dem Account
   - **Zahlungsdatum**: 15. Tag des Folgemonats
   - **Zahlungsmethode**: Banküberweisung oder AdSense

---

## 🎯 **5. CHECKLISTE VOR LAUNCH**

### **Technisch**:
- [ ] Release Build getestet (iOS & Android)
- [ ] App-Icon erstellt (1024x1024px)
- [ ] IAP-Produkt `pantomime_premium` in beiden Stores erstellt
- [ ] Produkt-ID stimmt mit Code überein (`pantomime_premium`)

### **Content**:
- [ ] Screenshots für alle Geräte-Größen erstellt
- [ ] App-Beschreibung geschrieben (kurz & lang)
- [ ] Keywords definiert
- [ ] Datenschutzerklärung & Nutzungsbedingungen vorhanden
- [ ] Feature Graphic erstellt (Android)

### **Legal**:
- [ ] Datenschutzerklärung URL eingetragen
- [ ] Kontakt-E-Mail angegeben
- [ ] Steuerinformationen ausgefüllt
- [ ] Bankkonto hinterlegt

### **Testing**:
- [ ] TestFlight Beta getestet (iOS)
- [ ] Internal Testing getestet (Android)
- [ ] IAP-Purchase funktioniert
- [ ] Premium-Features funktionieren nach Kauf

---

## 📊 **6. NACH DEM LAUNCH**

### **Monitoring**:
- **App Store Connect**: Analytics → Nutzer, Downloads, Revenues
- **Google Play Console**: Statistiken → Nutzer, Installationen, Einnahmen

### **User Feedback**:
- **Reviews beantworten** (beide Stores)
- **Crash-Reports** überprüfen (falls Firebase aktiviert)
- **Feature-Requests** sammeln

### **Updates planen**:
- **Feature-Updates**: Neue Spielmodi, Kategorien, etc.
- **Bug-Fixes**: Kritische Bugs schnell beheben
- **Performance**: App-Optimierungen

---

## 🔧 **7. HILFREICHE LINKS**

### **Apple**:
- App Store Connect: https://appstoreconnect.apple.com
- Developer Portal: https://developer.apple.com
- App Store Review Guidelines: https://developer.apple.com/app-store/review/guidelines/

### **Google**:
- Play Console: https://play.google.com/console
- Android Developers: https://developer.android.com
- Play Policies: https://play.google.com/about/developer-content-policy/

### **Flutter**:
- Flutter Build Guide: https://docs.flutter.dev/deployment
- iOS Deployment: https://docs.flutter.dev/deployment/ios
- Android Deployment: https://docs.flutter.dev/deployment/android

---

## 💡 **Tipps & Tricks**

1. **Screenshots erstellen**:
   - Nutze einen Screenshot-Generator-Tool (z.B. AppMockUp)
   - Oder erstelle Screenshots direkt auf echten Geräten

2. **App Store Optimierung (ASO)**:
   - **Keywords optimieren**: Wähle relevante Suchbegriffe
   - **Beschreibung**: Erwähne Keywords natürlich
   - **Screenshots**: Zeige die besten Features

3. **Beta-Testing**:
   - Nutze TestFlight (iOS) und Internal Testing (Android)
   - Lass Freunde und Familie testen
   - Sammle Feedback vor dem Launch

4. **Preisstrategie**:
   - Starte mit €2,99 für Premium
   - Beobachte Conversion Rate
   - Experimentiere mit Preisen (z.B. Launch-Angebot €1,99)

5. **Marketing**:
   - Social Media Posts (Instagram, TikTok)
   - App-Review-Sites kontaktieren
   - Influencer Outreach

---

## ⚠️ **Häufige Fehler vermeiden**

1. **IAP-Produkt-ID**:
   - Muss EXAKT mit Code übereinstimmen: `pantomime_premium`
   - Prüfe in beiden Stores, dass Produkt aktiviert ist

2. **Version Codes**:
   - iOS: Build Number muss steigen
   - Android: Version Code muss immer höher sein!

3. **Bundles/IDs**:
   - iOS: Bundle Identifier muss in App Store Connect übereinstimmen
   - Android: Package Name in `build.gradle` muss übereinstimmen

4. **Test-Accounts**:
   - Verwende separate Test-Accounts für IAP-Testing
   - Nicht dein persönliches Apple/Google Account verwenden!

---

## 🎉 **Fazit**

Mit diesem Guide solltest du:
- ✅ Die App erfolgreich in beiden Stores einreichen
- ✅ In-App-Purchases korrekt einrichten
- ✅ Updates durchführen
- ✅ Zahlungen erhalten

**Geschätzte Timeline**:
- **Vorbereitung**: 1-2 Wochen (Screenshots, Beschreibung, etc.)
- **Review-Zeit**: 1-7 Tage
- **Erste Zahlungen**: 1-2 Monate nach Launch (abhängig von Verkäufen)

**Viel Erfolg beim Launch! 🚀**

