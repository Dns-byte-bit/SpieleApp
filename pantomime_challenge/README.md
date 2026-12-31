# Panto

Partyspiel für ein Handy und alle im Raum. Offline, ohne Anmeldung.

**Karte:** Jeder richtige Begriff ist ein Feld auf der Dschungelkarte. Wer im Ziel ist, gewinnt; die Runde wird noch fertig gespielt. Karte und Figuren kommen aus `tools/render_map.py`.

**Vier Spiele:** Im Mix rät ein Team auf Zeit und läuft für jeden Treffer ein Feld auf der Karte; Pantomime, Zeichnen, Erklären, Tabu und Geräusche wechseln sich ab, jede Art mit passenden Begriffen. Wavelength ist ein eigenes Spiel ohne Zeit und ohne Karte: Begriff eintippen, Zeiger heimlich einstellen, raten lassen, Punkte sammeln. Sag es nicht! (3 bis 10 Leute, ohne Teams): Jeder hat ein verbotenes Wort, einer ohne es zu wissen ein anderes. Reihum antworten alle mit einem Wort auf drei Fragen, dann zeigen sie auf den einen. Wortpaare und Fragen stehen in `lib/data/hush_words.dart`. Pokerface (2 bis 10 Leute, ohne Teams) ist das alte Lügenmäxchen mit dem Handy als Becher: heimlich eine Zahl anschauen, laut mehr sagen als der Letzte, und wer nicht glaubt, ruft „PANTO!“. Drei Herzen, der Letzte gewinnt.

**Ablauf:** Spiel wählen, zwei bis vier Teams, „Bereit“, raten, weitergeben. Zeit, Strecke, Themen und Extra-Aufgaben (bei Wavelength: Runden) lassen sich unter „Ändern“ anpassen.

**Eigene Wörter:** Vor dem Spiel lassen sich Freunde, Insider und Orte eintippen. Jedes kommt im Mix höchstens einmal pro Spiel dran. Sie bleiben auf dem Gerät.

**Figuren:** Eigene Bilder kommen nach `assets/figures`, siehe [Anleitung](assets/figures/LIESMICH.md).

**3D-Objekte:** Buchstaben und Gegenstände in `assets/objects` entstehen mit Blender aus `tools/render_objects.py`. Die Spielerköpfe bestehen aus Schichten in `assets/heads` aus `tools/render_heads.py`; Auswahl in `lib/game/look.dart`, Anzeige in `lib/ui/head.dart`.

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
