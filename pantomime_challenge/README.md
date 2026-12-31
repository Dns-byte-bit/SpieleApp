# Panto

Partyspiel für ein Handy und alle im Raum. Offline, ohne Anmeldung.

**Karte:** Jeder richtige Begriff ist ein Feld auf der Dschungelkarte. Wer im Ziel ist, gewinnt; die Runde wird noch fertig gespielt. Karte und Figuren kommen aus `tools/render_map.py`.

**Drei Spiele:** Im Mix rät ein Team auf Zeit und läuft für jeden Treffer ein Feld auf der Karte; Pantomime, Zeichnen, Erklären, Tabu und Geräusche wechseln sich ab, jede Art mit passenden Begriffen. Wavelength ist ein eigenes Spiel ohne Zeit und ohne Karte: Begriff eintippen, Zeiger heimlich einstellen, raten lassen, Punkte sammeln. Geheimauftrag (3 bis 10 Leute, ohne Teams): Das Handy geht herum, jeder sieht heimlich eine Person und wozu er sie bringen soll. Dann reden alle; wer es schafft, ruft „PANTO!“. Drei Punkte gewinnen. Aufträge und Fragen stehen in `lib/data/missions.dart`.

**Ablauf:** Spiel wählen, zwei bis vier Teams, „Bereit“, raten, weitergeben. Zeit, Strecke, Themen und Extra-Aufgaben (bei Wavelength: Runden) lassen sich unter „Ändern“ anpassen.

**Eigene Wörter:** Vor dem Spiel lassen sich Freunde, Insider und Orte eintippen. Jedes kommt im Mix höchstens einmal pro Spiel dran. Sie bleiben auf dem Gerät.

**Figuren:** Eigene Bilder kommen nach `assets/figures`, siehe [Anleitung](assets/figures/LIESMICH.md).

**3D-Objekte:** Buchstaben und Gegenstände in `assets/objects` entstehen mit Blender aus `tools/render_objects.py`. Die Spielerköpfe bei Geheimauftrag bestehen aus Schichten in `assets/heads` aus `tools/render_heads.py`; Auswahl in `lib/game/look.dart`, Anzeige in `lib/ui/head.dart`.

**Aufbau:** `lib/game` Spiellogik, `lib/data` Begriffe und Karten, `lib/ui` Farben, Schrift und Bausteine, `lib/screens` Bildschirme.

## 🚀 Installation

```bash
flutter pub get
flutter run
```

## 📱 Plattformen

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux


## 🎯 Zielgruppe

- Familien und Freunde
- Party-Spiele
- Teambuilding
- Kinder (ab 6 Jahren)
- Erwachsene

## 📄 Lizenz

MIT License - siehe LICENSE Datei für Details.

## 🤝 Beitragen

Beiträge sind willkommen! Bitte erstelle einen Pull Request oder öffne ein Issue.

## 📞 Support

Bei Fragen oder Problemen:
- GitHub Issues
- Email: denisboztepecontact@gmail.com

---

**Entwickelt mit ❤️ und Flutter**
