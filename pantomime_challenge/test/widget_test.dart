import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pantomime_challenge/data/words.dart';
import 'package:pantomime_challenge/game/game.dart';
import 'package:pantomime_challenge/game/game_mode.dart';
import 'package:pantomime_challenge/main.dart';
import 'package:pantomime_challenge/screens/map_screen.dart';
import 'package:pantomime_challenge/screens/play_screen.dart';
import 'package:pantomime_challenge/screens/result_screen.dart';
import 'package:pantomime_challenge/screens/wavelength_screen.dart';
import 'package:pantomime_challenge/services/settings_service.dart';
import 'package:pantomime_challenge/services/statistics_service.dart';
import 'package:pantomime_challenge/ui/figure.dart';
import 'package:pantomime_challenge/ui/widgets.dart';
import 'package:pantomime_challenge/utils/sound_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

const sizes = {'klein': Size(320, 568), 'normal': Size(390, 844), 'Tablet': Size(820, 1180)};

Finder button(String label) => find.widgetWithText(PillButton, label);

Game game(GameMode mode, {int fields = 2}) => Game(
  teams: [Team('Die Lauten', 0), Team('Die Schlauen', 1)],
  settings: GameSettings(mode: mode, fields: fields, seconds: 30, challenges: true),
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
  });

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    SharedPreferences.setMockInitialValues({'sound_enabled': false});
    await SettingsService().initialize();
    await StatisticsService().initialize();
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

  testWidgets('alle Kategorien sind kostenlos wählbar', (t) async {
    await show(t);
    await t.tap(button('Spielen'));
    await settle(t);
    await t.tap(find.text('Ändern'));
    await settle(t);
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    await t.ensureVisible(find.text('Promis'));
    await t.tap(find.text('Promis'));
    await settle(t);
    await t.ensureVisible(button('Übernehmen'));
    await t.tap(button('Übernehmen'));
    await settle(t);
    expect(find.textContaining('4 Kategorien'), findsOneWidget);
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

  testWidgets('Wavelength: Begriff nötig, dann verdeckt, dann Punkte', (t) async {
    final g = game(GameMode.wavelength);
    await show(t, WavelengthScreen(game: g));
    await t.tap(button('Verdecken'), warnIfMissed: false);
    await settle(t);
    expect(button('Auflösen'), findsNothing);
    await t.enterText(find.byType(TextField), 'Lava');
    await t.pump();
    await t.tap(button('Verdecken'));
    await settle(t);
    await t.tap(button('Auflösen'));
    await settle(t);
    expect(find.text('10 Felder vor'), findsOneWidget);
    await t.tap(button('Zur Karte'));
    await settle(t);
    expect(g.teams.first.score, 10);
    await t.pump(const Duration(seconds: 5));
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

  testWidgets('kein Begriff bricht mitten im Wort um', (t) async {
    final words = {
      for (final list in categoryWords.values)
        for (final term in list) ...term.split(' '),
      'Flughafen',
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
    for (final mode in GameMode.values) {
      testWidgets('kein Überlauf: ${mode.label}, $name', (t) async {
        await show(t, null, size);
        if (mode == GameMode.mix) {
          await t.tap(button('Spielen'));
        } else {
          await t.scrollUntilVisible(find.text(mode.label), 120, scrollable: find.byType(Scrollable).last);
          await settle(t);
          await t.tap(find.text(mode.label));
        }
        await settle(t);
        await t.tap(find.text('Team'));
        await settle(t);
        await t.tap(button('Los geht’s'));
        await settle(t);
        if (mode == GameMode.wavelength) return;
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
