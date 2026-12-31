import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pantomime_challenge/data/scales.dart';
import 'package:pantomime_challenge/data/taboo_cards.dart';
import 'package:pantomime_challenge/data/words.dart';
import 'package:pantomime_challenge/game/hush_game.dart';
import 'package:pantomime_challenge/game/pokerface_game.dart';
import 'package:pantomime_challenge/game/game.dart';
import 'package:pantomime_challenge/game/game_mode.dart';
import 'package:pantomime_challenge/main.dart';
import 'package:pantomime_challenge/screens/hush_screen.dart';
import 'package:pantomime_challenge/screens/pokerface_screen.dart';
import 'package:pantomime_challenge/screens/look_sheet.dart';
import 'package:pantomime_challenge/ui/head.dart';
import 'package:pantomime_challenge/game/look.dart';
import 'package:pantomime_challenge/screens/map_screen.dart';
import 'package:pantomime_challenge/screens/play_screen.dart';
import 'package:pantomime_challenge/screens/result_screen.dart';
import 'package:pantomime_challenge/screens/statistics_screen.dart';
import 'package:pantomime_challenge/screens/tutorial_screen.dart';
import 'package:pantomime_challenge/screens/wavelength_screen.dart';
import 'package:pantomime_challenge/services/own_words.dart';
import 'package:pantomime_challenge/services/player_names.dart';
import 'package:pantomime_challenge/services/settings_service.dart';
import 'package:pantomime_challenge/services/statistics_service.dart';
import 'package:pantomime_challenge/ui/figure.dart';
import 'package:pantomime_challenge/ui/theme.dart';
import 'package:pantomime_challenge/ui/widgets.dart';
import 'package:pantomime_challenge/utils/sound_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

const sizes = {'klein': Size(320, 568), 'normal': Size(390, 844), 'Tablet': Size(820, 1180)};

Finder button(String label) => find.widgetWithText(PillButton, label);

Game game(GameMode mode, {int fields = 2, int rounds = 5}) => Game(
  teams: [Team('Die Lauten', 0), Team('Die Schlauen', 1)],
  settings: GameSettings(mode: mode, fields: fields, rounds: rounds, seconds: 30, challenges: true),
);

Future<void> show(WidgetTester t, [Widget? home, Size size = const Size(390, 844)]) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.reset);
  await t.pumpWidget(home == null ? const PantoApp() : PantoApp(home: home));
  await t.pump(const Duration(seconds: 1));
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() async {
    final font = FontLoader('TitanOne')..addFont(rootBundle.load('assets/fonts/TitanOne-Regular.ttf'));
    await font.load();
    final text = FontLoader('Figtree')
      ..addFont(rootBundle.load('assets/fonts/Figtree_500Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Figtree_700Bold.ttf'));
    await text.load();
  });

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    SharedPreferences.setMockInitialValues({'sound_enabled': false});
    await SettingsService().initialize();
    await StatisticsService().initialize();
    await OwnWords().initialize();
    await PlayerNames().initialize();
    Figures.register(const []);
  });

  testWidgets('in drei Schritten vom Start zum ersten Begriff', (t) async {
    await show(t);
    await t.tap(button('Spielen'));
    await settle(t);
    await t.tap(button('Los geht’s'));
    await settle(t);
    await t.tap(button('Bereit'));
    await settle(t);
    expect(button('Richtig'), findsOneWidget);
    expect(button('Überspringen'), findsOneWidget);
  });

  testWidgets('Spielen startet immer den Mix', (t) async {
    SharedPreferences.setMockInitialValues({'sound_enabled': false, 'last_mode': 'draw'});
    await show(t);
    await t.tap(button('Spielen'));
    await settle(t);
    expect(find.text(GameMode.mix.tagline), findsOneWidget);
  });

  testWidgets('Themen sind frei wählbar', (t) async {
    await show(t);
    await t.tap(button('Spielen'));
    await settle(t);
    await t.tap(find.text('Ändern'));
    await settle(t);
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    for (final c in ['Tiere', 'Essen']) {
      await t.ensureVisible(find.text(c));
      await t.tap(find.text(c));
    }
    await settle(t);
    await t.ensureVisible(button('Übernehmen'));
    await t.tap(button('Übernehmen'));
    await settle(t);
    expect(find.textContaining('2 Themen'), findsOneWidget);
  });

  testWidgets('eigene Wörter: eintippen, bleiben gespeichert, spielen mit, wieder weg', (t) async {
    for (final size in sizes.values) {
      await t.pumpWidget(const SizedBox());
      await OwnWords().add('');
      for (final w in OwnWords().words) {
        await OwnWords().remove(w);
      }
      await show(t, null, size);
      await t.tap(button('Spielen'));
      await settle(t);
      await t.tap(find.text('Hinzufügen'));
      await settle(t);
      await t.enterText(find.byType(TextField), '  Oma   Erika , Tim, tim,,');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await settle(t);
      expect(OwnWords().words, ['Tim', 'Oma Erika']);
      await t.enterText(find.byType(TextField), 'Herr Müller');
      await t.ensureVisible(button('Fertig'));
      await t.tap(button('Fertig'));
      await settle(t);
      expect(find.text('3 eigene Wörter'), findsOneWidget);

      await OwnWords().initialize();
      expect(OwnWords().inGame, hasLength(3));

      await t.tap(find.text('Bearbeiten'));
      await settle(t);
      await t.ensureVisible(find.text('Tim'));
      await t.tap(find.text('Tim'));
      await settle(t);
      await t.ensureVisible(find.byType(Switch));
      await t.tap(find.byType(Switch));
      await settle(t);
      await t.ensureVisible(button('Fertig'));
      await t.tap(button('Fertig'));
      await settle(t);
      expect(find.text('2 eigene Wörter, aus'), findsOneWidget);
      expect(OwnWords().inGame, isEmpty);

      await OwnWords().setActive(true);
      await t.tap(button('Los geht’s'));
      await settle(t);
      expect(t.widget<PlayScreen>(find.byType(PlayScreen)).game.settings.ownWords, ['Herr Müller', 'Oma Erika']);
    }
  });

  testWidgets('ganzes Spiel bis zum Sieger, mit Statistik', (t) async {
    final g = game(GameMode.pantomime);
    await show(t, PlayScreen(game: g));
    for (final hits in [2, 0]) {
      await t.tap(button('Bereit'));
      await settle(t);
      for (var i = 0; i < hits; i++) {
        await t.tap(button('Richtig'));
        await settle(t);
      }
      await t.pump(const Duration(seconds: 31));
      await settle(t);
      await t.tap(button('Zur Karte'));
      await settle(t);
      await t.pump(const Duration(seconds: 2));
      await settle(t);
      expect(find.textContaining('Im Ziel!'), hits > 0 ? findsOneWidget : findsNothing);
      await t.tap(find.byType(PillButton).last);
      await settle(t);
    }
    expect(find.text('gewinnt!'), findsOneWidget);
    expect(g.winners.single.name, 'Die Lauten');
    expect(StatisticsService().getStatistics()['Pantomime_games'], 1);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('App im Hintergrund hält die Zeit an', (t) async {
    await show(t, PlayScreen(game: game(GameMode.explain)));
    await t.tap(button('Bereit'));
    await settle(t);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await settle(t);
    await t.pump(const Duration(seconds: 60));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(t);
    expect(button('Weiterspielen'), findsOneWidget);
    await t.tap(button('Weiterspielen'));
    await settle(t);
    expect(button('Richtig'), findsOneWidget);
  });

  testWidgets('Bewegung reduzieren verkürzt nicht die Spielzeit', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(t, PlayScreen(game: game(GameMode.explain)));
    await t.tap(button('Bereit'));
    await t.pump();
    await t.pump(const Duration(seconds: 20));
    expect(button('Richtig'), findsOneWidget);
    await t.pump(const Duration(seconds: 12));
    await settle(t);
    expect(button('Richtig'), findsNothing);
  });

  testWidgets('Zeichnen verdeckt den Begriff', (t) async {
    final g = game(GameMode.draw);
    await show(t, PlayScreen(game: g));
    await t.tap(button('Bereit'));
    await settle(t);
    final term = g.current!.term;
    expect(find.text(term), findsOneWidget);
    await t.tap(button('Verdecken und zeichnen'));
    await settle(t);
    expect(find.text(term), findsNothing);
    await t.drag(find.byType(CustomPaint).last, const Offset(20, 20), warnIfMissed: false);
  });

  testWidgets('Wavelength: Zeiger einstellen, verdecken, raten, Punkte, nie eine Karte', (t) async {
    final g = game(GameMode.wavelength, rounds: 1);
    await show(t, WavelengthScreen(game: g));
    expect(find.text('Runde 1 von 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Position auf der Skala'), findsNothing);
    for (final team in g.teams.toList()) {
      expect(find.text(team.name), findsWidgets);
      await t.tap(button('Bereit'));
      await settle(t);
      final dial = find.bySemanticsLabel('Position auf der Skala');
      expect(button('Erst etwas eintippen'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'Lava');
      await t.pump();
      await t.tap(button('Jetzt den Zeiger einstellen'));
      await settle(t);
      expect(button('Auflösen'), findsNothing, reason: 'erst einstellen');
      await t.tapAt(t.getTopLeft(dial) + const Offset(5, 160));
      await settle(t);
      expect(t.getSemantics(dial).value, isNot('50 Prozent'));
      await t.tap(button('Verdecken'));
      await settle(t);
      expect(t.getSemantics(dial).value, '50 Prozent', reason: 'die Stelle bleibt geheim');
      expect(find.text('Lava'), findsOneWidget, reason: 'das Team sieht den Begriff');
      if (team == g.teams.first) {
        await t.tapAt(t.getTopLeft(dial) + const Offset(5, 160));
        await settle(t);
      }
      await t.tap(button('Auflösen'));
      await settle(t);
      expect(find.text(team == g.teams.last ? 'Kein Punkt' : '3 Punkte'), findsOneWidget);
      await t.tap(button('Weiter'));
      await settle(t);
      expect(find.byType(MapScreen), findsNothing);
      if (team == g.teams.first) expect(find.text('0 Punkte'), findsOneWidget);
    }
    expect(find.byType(ResultScreen), findsOneWidget);
    expect(find.text('3 Punkte'), findsOneWidget);
    expect(StatisticsService().getAchievements(), contains('bullseye'));
    expect(StatisticsService().getAchievements(), isNot(contains('speed_demon')));
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('Wavelength: mit offener Tastatur sieht man Feld und beide Enden', (t) async {
    for (final (size, keyboard) in [(const Size(320, 568), 253.0), (const Size(390, 844), 336.0)]) {
      await t.pumpWidget(const SizedBox());
      await show(t, WavelengthScreen(game: game(GameMode.wavelength)), size);
      await t.tap(button('Bereit'));
      await settle(t);
      await t.tap(find.byType(TextField));
      t.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await settle(t);
      final field = t.getRect(find.byType(TextField));
      expect(field.bottom, lessThanOrEqualTo(t.getRect(find.byType(PillButton)).top));
      expect(field.top, greaterThan(90), reason: 'über dem Feld stehen die Enden der Skala');
      t.view.resetViewInsets();
    }
  });

  testWidgets('Pokerface: Namen eintippen, dann geht es los', (t) async {
    for (final size in sizes.values) {
      await t.pumpWidget(const SizedBox());
      for (final n in PlayerNames().names) {
        await PlayerNames().remove(n);
      }
      await show(t, null, size);
      await t.tap(find.text('Pokerface'));
      await settle(t);
      await t.tap(button('Wer spielt mit?'));
      await settle(t);
      await t.enterText(find.byType(TextField), 'Lisa, lisa');
      await t.ensureVisible(button('Fertig'));
      await t.tap(button('Fertig'));
      await settle(t);
      expect(button('Los geht’s'), findsNothing, reason: 'einer allein reicht nicht');
      await t.tap(button('Mindestens 2 Leute'));
      await settle(t);
      await t.enterText(find.byType(TextField), 'Tim, Omar');
      await t.ensureVisible(button('Fertig'));
      await t.tap(button('Fertig'));
      await settle(t);
      expect(find.byType(Head), findsNWidgets(3));
      await PlayerNames().initialize();
      expect(PlayerNames().names, ['Lisa', 'Tim', 'Omar'], reason: 'bleibt gespeichert');
      await t.tap(button('Los geht’s'));
      await settle(t);
      expect(find.byType(PokerfaceScreen), findsOneWidget);
    }
  });

  testWidgets('Köpfe: jeder andere, anpassen, bleibt gespeichert, entfernen', (t) async {
    for (final size in sizes.values) {
      await t.pumpWidget(const SizedBox());
      for (final n in PlayerNames().names) {
        await PlayerNames().remove(n);
      }
      await PlayerNames().add([for (var i = 0; i < 10; i++) 'Maximilianus $i'].join(','));
      final looks = [for (final n in PlayerNames().names) PlayerNames().lookOf(n)];
      expect({for (final l in looks) l.wall}, hasLength(10));
      expect({for (final l in looks) l.hair}, hasLength(10));
      await show(t, null, size);
      await t.tap(find.text('Pokerface'));
      await settle(t);
      await t.tap(find.text('Ändern'));
      await settle(t);
      await t.ensureVisible(find.text('Maximilianus 4'));
      await t.tap(find.text('Maximilianus 4'));
      await settle(t);
      for (final (tab, choice) in [('Haut', 'Dunkel'), ('Haare', 'Locken'), ('Farbe', 'Rot'), ('Extras', 'Brille')]) {
        await t.ensureVisible(find.text(tab));
        await t.tap(find.text(tab));
        await settle(t);
        final option = find.bySemanticsLabel(choice);
        await t.ensureVisible(option);
        await t.tap(option);
        await settle(t);
      }
      await PlayerNames().initialize();
      final l = PlayerNames().lookOf('Maximilianus 4');
      expect((l.skin, l.hair, l.tone, l.extra), (3, 'curls', 3, 'glasses'));
      expect(l.wall, looks[4].wall);

      await t.tap(find.text('Haare'));
      await settle(t);
      await t.ensureVisible(find.bySemanticsLabel('Glatze'));
      await t.tap(find.bySemanticsLabel('Glatze'));
      await settle(t);
      expect(find.text('Farbe'), findsNothing, reason: 'nichts zu färben');
      await t.ensureVisible(find.text('Maximilianus 4 entfernen'));
      await t.tap(find.text('Maximilianus 4 entfernen'));
      await settle(t);
      expect(find.byType(LookSheet), findsNothing);
      expect(PlayerNames().names, hasLength(9));
      expect(PlayerNames().lookOf('Maximilianus 5'), looks[5]);
    }
  });

  test('Köpfe: kaputte und fehlende Daten stören nicht', () async {
    expect(Look.parse('9,quatsch,-3,nix,99'), const Look(skin: 4, tone: 0, wall: 9));
    expect(Look.parse(''), const Look());
    const l = Look(skin: 2, hair: '', tone: 6, extra: 'beard', wall: 7);
    expect(Look.parse('$l'), l);
    SharedPreferences.setMockInitialValues({
      'player_names': ['Lisa', 'Tim'],
    });
    await PlayerNames().initialize();
    expect(PlayerNames().lookOf('Lisa'), isNot(PlayerNames().lookOf('Tim')), reason: 'Namen aus der alten Version');
  });

  testWidgets('Sag es nicht: herumgeben, reden, abstimmen, bis zum Sieger, mit 3 und 10 Leuten', (t) async {
    for (final size in sizes.values) {
      for (final n in [3, 10]) {
        final g = HushGame(names: [for (var i = 0; i < n; i++) 'Maximilianus $i']);
        await t.pumpWidget(const SizedBox());
        await show(t, HushScreen(game: g), size);

        Future<void> tap(Finder f) async {
          await t.ensureVisible(f);
          await t.tap(f);
          await settle(t);
        }

        double overflow() => t.state<ScrollableState>(find.byType(Scrollable).first).position.maxScrollExtent;

        Future<void> deal() async {
          for (final p in g.players) {
            final next = button(p == g.players.last ? 'Alle haben geschaut' : 'Weitergeben');
            expect(find.text(p.name), findsOneWidget);
            expect(find.text(g.word), findsNothing, reason: 'verdeckt');
            expect(find.text('???'), findsNothing, reason: 'verdeckt');
            await t.tap(next);
            await settle(t);
            expect(find.text(p.name), findsOneWidget, reason: 'erst anschauen');
            await tap(find.text('Antippen zum Anschauen'));
            expect(find.text(g.word), p == g.clueless ? findsNothing : findsOneWidget);
            expect(find.text('???'), p == g.clueless ? findsOneWidget : findsNothing);
            expect(overflow(), 0);
            await tap(next);
          }
        }

        // Wort gefallen, richtig getippt.
        await deal();
        expect(find.text(g.word), findsNothing, reason: 'auf dem Tisch steht es nicht');
        expect(overflow(), 0);
        final q = g.question;
        await tap(find.text('Andere Frage'));
        expect(g.question, isNot(q));
        await tap(button('PANTO! Wort gefallen'));
        await tap(find.text(g.clueless.name));
        expect(find.text('Erwischt! Es war ${g.clueless.name}'), findsOneWidget);
        expect(g.players.where((p) => p.score == 1), hasLength(n - 1));

        // Vorher abgestimmt, keiner einig.
        await tap(button('Nächste Runde'));
        await deal();
        final hidden = g.clueless, before = hidden.score;
        await tap(button('Jetzt abstimmen'));
        await tap(button('Wir sind uns nicht einig'));
        expect(find.text('Reingelegt! Es war ${hidden.name}'), findsOneWidget);
        expect(hidden.score, before + 2);
        await tap(button('Fertig'));
        expect(StatisticsService().getStatistics()['SagEsNicht_games'], isNotNull);
        await tap(button('Nochmal'));
        expect(find.text('Runde 1'), findsOneWidget);
      }
    }
  });

  testWidgets('Sag es nicht: Die Uhr läuft, hält bei Pause an und endet bei der Abstimmung', (t) async {
    final g = HushGame(names: ['Lisa', 'Tim', 'Omar']);
    await show(t, HushScreen(game: g), sizes.values.first);
    for (final p in g.players) {
      await t.tap(find.text('Antippen zum Anschauen'));
      await settle(t);
      await t.tap(button(p == g.players.last ? 'Alle haben geschaut' : 'Weitergeben'));
      await settle(t);
    }
    await t.pump(const Duration(seconds: 30));
    String clock() =>
        t.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? '').firstWhere(RegExp(r'^\d:\d\d$').hasMatch);
    final before = clock();
    expect(before, startsWith('1:'));
    await t.tap(find.byIcon(Icons.pause_rounded));
    await settle(t);
    await t.pump(const Duration(seconds: 200));
    expect(clock(), before, reason: 'steht während der Pause');
    await t.tap(find.text('Weiterspielen'));
    await settle(t);
    for (var i = 0; i < 120; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await settle(t);
    expect(find.text('Wer kannte das Wort nicht?'), findsOneWidget);
    expect(find.textContaining('Vorsicht'), findsNothing, reason: 'niemand hat es gesagt');
  });

  testWidgets('Pokerface: schauen, weitergeben, PANTO, Herzen, bis zum Sieger, mit 2, 3 und 10 Leuten', (t) async {
    for (final size in sizes.values) {
      for (final n in [2, 3, 10]) {
        final g = PokerfaceGame(names: [for (var i = 0; i < n; i++) 'Maximilianus $i']);
        await t.pumpWidget(const SizedBox());
        await show(t, PokerfaceScreen(game: g), size);

        Future<void> tap(Finder f) async {
          await t.ensureVisible(f);
          await t.tap(f);
          await settle(t);
        }

        Future<void> look() async {
          expect(find.text('${g.number}'), findsNothing, reason: 'verdeckt, bis jemand tippt');
          await t.tap(button('Weitergeben'));
          await settle(t);
          expect(find.text(g.current.name), findsOneWidget, reason: 'erst anschauen');
          await tap(find.text('Antippen zum Anschauen'));
          expect(find.text('${g.number}'), findsOneWidget);
          expect(t.state<ScrollableState>(find.byType(Scrollable).first).position.maxScrollExtent, 0);
        }

        // Der Nächste hat noch nicht geschaut: gemeint ist der Letzte.
        final first = g.current, number = g.number;
        expect(find.textContaining('PANTO!'), findsNothing, reason: 'noch hat niemand etwas gesagt');
        await look();
        await tap(button('Weitergeben'));
        await tap(button('PANTO! ${first.name} lügt'));
        expect(find.text('$number'), findsOneWidget);
        await tap(button('Ja, gelogen'));
        expect(first.hearts, 2);
        expect(find.text('${first.name} verliert ein Herz'), findsOneWidget);
        await tap(button('Weiter'));
        expect(g.current, first);

        // Ehrlich: Wer gerufen hat, zahlt. Zu zweit ist klar, wer das war.
        await look();
        await tap(button('PANTO! ${first.name} lügt'));
        await tap(button('Nein, alles wahr'));
        final caller = g.players.firstWhere((p) => p != first);
        if (n > 2) {
          expect(find.text(first.name), findsNothing, reason: 'man zweifelt sich nicht selbst an');
          await tap(find.text(caller.name));
        }
        expect((first.hearts, caller.hearts), (2, 2));

        while (!g.finished) {
          await tap(button('Weiter'));
          await look();
          await tap(button('PANTO! ${g.current.name} lügt'));
          await tap(button('Ja, gelogen'));
        }
        await tap(button('Zum Sieger'));
        expect(find.text('${g.active.single.name} gewinnt'), findsOneWidget);
        expect(StatisticsService().getStatistics()['Pokerface_games'], isNotNull);
        await tap(button('Nochmal'));
        expect(find.text('Runde 1'), findsOneWidget);
      }
    }
  });

  testWidgets('auf dem Start stehen genau drei Spiele, Wavelength ohne Felder', (t) async {
    await show(t);
    for (final m in GameMode.mixable) {
      expect(find.text(m.label), findsNothing);
    }
    await t.tap(find.text('Wavelength'));
    await settle(t);
    expect(find.text('5 Runden'), findsOneWidget);
    expect(find.textContaining('Felder'), findsNothing);
    await t.tap(find.text('Ändern'));
    await settle(t);
    expect(find.text('Themen'), findsNothing);
    await t.tap(find.text('Kurz, 3 Runden'));
    await settle(t);
    await t.tap(button('Übernehmen'));
    await settle(t);
    expect(find.text('3 Runden'), findsOneWidget);
  });

  testWidgets('jeder Ton ist da und kommt an der richtigen Stelle', (t) async {
    for (final s in Sfx.values) {
      expect((await rootBundle.load('assets/${SoundHelper.asset(s)}')).lengthInBytes, greaterThan(1000));
    }
    final heard = <Sfx>[];
    SoundHelper.onPlay = heard.add;
    addTearDown(() => SoundHelper.onPlay = null);
    final g = game(GameMode.pantomime, fields: 12);
    await show(t, PlayScreen(game: g));
    await t.tap(button('Bereit'));
    await settle(t);
    await t.tap(button('Richtig'));
    await settle(t);
    await t.tap(button('Überspringen'));
    await settle(t);
    expect(heard, [Sfx.start, Sfx.right, Sfx.skip]);
    heard.clear();
    await t.pump(const Duration(seconds: 25));
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(heard.where((s) => s == Sfx.tick), isNotEmpty);
    expect(heard.last, Sfx.timeup);

    heard.clear();
    final far = game(GameMode.mix, fields: 12);
    final team = far.team;
    far.commitTurn(points: 12);
    await t.pumpWidget(const SizedBox());
    await show(t, MapScreen(game: far, moved: team));
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(heard.where((s) => s.name.startsWith('hop')).length, 12);
    expect(heard.last, Sfx.goal);

    heard.clear();
    await t.pumpWidget(const SizedBox());
    await show(t, ResultScreen(game: far));
    expect(heard, [Sfx.win]);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('alles in einem Zug: die Figur läuft bis zum Tempel', (t) async {
    Rect image(String name) =>
        t.getRect(find.byWidgetPredicate((w) => w is Image && '${w.image}'.contains('assets/map/$name.webp')));
    for (final fields in [12, 20, 30]) {
      final g = game(GameMode.mix, fields: fields);
      final team = g.team;
      g.commitTurn(points: fields + 3);
      await show(t, MapScreen(key: UniqueKey(), game: g, moved: team));
      expect(image('pawn_rot').top, greaterThan(image('goal').bottom), reason: '$fields: startet weit vor dem Ziel');
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 5));
      await settle(t);
      expect(find.textContaining('Im Ziel!'), findsOneWidget);
      expect((image('pawn_rot').center - image('goal').center).distance, lessThan(2), reason: '$fields');
      final map = image('jungle');
      expect((image('goal').center.dy - map.top) / map.height, lessThan(.25), reason: '$fields: Ziel liegt am Tempel');
      await t.pumpWidget(const SizedBox());
    }
  });

  test('Figuren werden am Dateinamen erkannt', () {
    Figures.register([
      'assets/figures/LIESMICH.md',
      'assets/figures/hello.webp',
      'assets/figures/win.png',
      'assets/x/right.png',
    ]);
    expect(Figures.path('hello'), 'assets/figures/hello.webp');
    expect(Figures.has('win'), isTrue);
    expect(Figures.has('right'), isFalse);
  });

  testWidgets('Skalen-Enden brechen nicht mitten im Wort um', (t) async {
    for (final word in {for (final s in scales) ...'${s.$1} ${s.$2}'.split(' ')}) {
      final tp = TextPainter(
        text: TextSpan(
          text: word,
          style: pantoText(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      expect(tp.width, lessThan((320 - 40 - 16) / 2), reason: '$word ${tp.width}');
    }
  });

  testWidgets('So geht’s und Statistik passen auf jedes Display', (t) async {
    for (final size in sizes.values) {
      for (final page in [const TutorialScreen(), const StatisticsScreen()]) {
        await t.pumpWidget(const SizedBox());
        await show(t, page, size);
        await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
        await settle(t);
      }
    }
  });

  testWidgets('kein Begriff bricht mitten im Wort um', (t) async {
    final words = {
      for (final list in categoryWords.values)
        for (final term in list) ...term.split(' '),
      for (final term in [...soundWords, ...tabooCards.keys]) ...term.split(' '),
    };
    for (final width in [272.0, 350.0]) {
      for (final word in words) {
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: width,
                  height: 200,
                  child: Center(child: BigWord(word, max: 76)),
                ),
              ),
            ),
          ),
        );
        final p = t.renderObject<RenderParagraph>(
          find.descendant(of: find.text(word), matching: find.byType(RichText)),
        );
        final tops = p.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: word.length)).map((b) => b.top);
        // Bindestriche sind erlaubte Trennstellen.
        if (!word.contains(RegExp('[-/–]'))) expect(tops.toSet().length, 1, reason: '$word bei $width');
      }
    }
  });

  // Ein Überlauf lässt den Test von selbst scheitern.
  sizes.forEach((name, size) {
    for (final mode in GameMode.games.where((m) => !m.solo)) {
      testWidgets('kein Überlauf: ${mode.label}, $name', (t) async {
        await show(t, null, size);
        await t.tap(mode == GameMode.mix ? button('Spielen') : find.text(mode.label));
        await settle(t);
        await t.tap(find.text('Team'));
        await settle(t);
        await t.tap(button('Los geht’s'));
        await settle(t);
        if (mode == GameMode.wavelength) {
          for (var i = 0; i < 6; i++) {
            for (final b in ['Bereit', 'Verdecken', 'Auflösen', 'Weiter']) {
              if (b == 'Verdecken') {
                await t.enterText(find.byType(TextField), 'Weltmeisterschaft');
                await t.tapAt(t.getCenter(find.bySemanticsLabel('Position auf der Skala')));
                await settle(t);
              }
              if (b == 'Verdecken' || b == 'Auflösen') {
                final scroll = t.state<ScrollableState>(find.byType(Scrollable).first).position;
                expect(scroll.maxScrollExtent, 0, reason: '$b: alles sichtbar');
              }
              await t.tap(button(b));
              await settle(t);
            }
          }
          expect(find.text('Runde 3 von 5'), findsOneWidget);
          return;
        }
        await t.tap(button('Bereit'));
        await settle(t);
        for (var i = 0; i < 12; i++) {
          await t.tap(button(i.isEven ? 'Richtig' : 'Überspringen'));
          await settle(t);
        }
        await t.pump(const Duration(seconds: 61));
        await settle(t);
        expect(find.text('6 Felder vor'), findsOneWidget);
        await t.tap(button('Zur Karte'));
        await settle(t);
        await t.pump(const Duration(seconds: 5));
        await settle(t);
        expect(find.text('Noch 14 Felder bis zum Ziel'), findsOneWidget);
        await t.tap(find.byType(PillButton).last);
        await settle(t);
        expect(button('Bereit'), findsOneWidget);
      });
    }
  });
}
