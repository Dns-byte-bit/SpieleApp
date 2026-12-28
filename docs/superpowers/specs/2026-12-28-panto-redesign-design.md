# Panto-Redesign: Entwurf und Plan

Freigegeben am 2026-12-28. Am selben Tag geändert: Die Figur entsteht außerhalb dieses Projekts. Die App läuft ohne Figur und hat feste Plätze dafür (`assets/figures/LIESMICH.md`).

**Ziel:** Panto wird ein hochwertiges, minimalistisches 3D-Partyspiel mit wiedererkennbarem Look. Wer die App öffnet, versteht in Sekunden, wie man startet, einen Modus wählt, Teams bildet und spielt.

**Nicht-Ziele:** Online-Spiel, Konten, Live-3D auf dem Gerät. **Darf nicht passieren:** Kinderspiel-Optik, volle Menüs, Animationen, die das Spiel aufhalten.

## Ansätze für die Figur

1. Feste Plätze für fertige Bilder und kurze Animationen (gewählt): läuft offline, der Code bleibt beim Austausch unberührt.
2. Live-3D im Gerät: frei drehbar, aber mehr Akku und eine größere App.

## Entscheidungen

- Ohne Figur tragen Schriftzug, Vollflächen und tastenartige Symbole mit Kante den Look.
- Kobaltblau ist die Grundfarbe, Gelb nur für die Hauptaktion, jeder Modus hat eine eigene Vollfläche.
- Modi: Pantomime, Zeichnen, Erklären, Tabu, Geräusche, Mix, Wavelength.
- Ablauf: Start, Teams, Bereit, Zug, Auswertung, Sieger. Zwei Teams, Zeit, Runden und Kategorien sind voreingestellt.
- Schrift Gabarito liegt in der App, kein Nachladen aus dem Netz.
- Begriffe, Premium-Sperren, Einstellungen, Statistik, Challenge-Karten und die Wavelength-Regeln bleiben erhalten.
- Animationen im Spiel dauern höchstens eine Sekunde und blockieren keine Eingabe. „Bewegung reduzieren“ wird beachtet.

## Aufgaben

1. `lib/ui/figure.dart`: Plätze für die Figur.
2. `lib/game/`: Spiellogik ohne Oberfläche, mit Tests.
3. `lib/ui/`: Farben, Schrift, Bausteine.
4. `lib/screens/`: Start, Teams, Spiel, Ergebnis, Wavelength; Einstellungen, Premium und Statistik angleichen.
5. Startbild angleichen, Altes entfernen.

## Worauf Tests besonders achten

- App wechselt im Zug in den Hintergrund: Timer pausiert.
- Doppeltes Tippen auf „Richtig“ zählt nur einmal.
- Begriffe gehen aus: neu mischen, nichts stürzt ab.
- Gleichstand am Ende: mehrere Sieger.
- Sehr lange Begriffe und kleine Displays: nichts läuft über.
