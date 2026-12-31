import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../game/game_mode.dart';
import '../game/look.dart';
import '../services/player_names.dart';
import '../ui/figure.dart';
import '../ui/head.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'settings_screen.dart';
import 'setup_screen.dart';

/// Startbildschirm: Schriftzug aus 3D-Buchstaben, Modi, Spielen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _lettersReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lettersReady) return;
    // Erst laden, dann fallen lassen, sonst sieht man die Bewegung nicht.
    Future.wait([
      for (final c in 'panto'.split('')) precacheImage(Prop.image('letter_$c'), context, onError: (_, __) {}),
    ]).then((_) {
      if (!mounted) return;
      setState(() => _lettersReady = true);
      Prop.precache(context);
    });
  }

  void _open([GameMode mode = GameMode.mix]) => Navigator.push(context, pantoRoute(SetupScreen(mode: mode)));

  Future<void> _share() => Share.share(
    'Panto – das Partyspiel mit Pantomime, Zeichnen, Tabu und mehr!\n'
    'https://apps.apple.com/app/id6853194587',
    subject: 'Lass uns Panto spielen!',
  );

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      body: Stage(
        color: PantoColors.orange,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RoundIcon(Icons.ios_share_rounded, label: 'Freunde einladen', onPressed: _share),
                        RoundIcon(
                          Icons.tune_rounded,
                          label: 'Einstellungen',
                          onPressed: () => Navigator.push(context, pantoRoute(const SettingsScreen())),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: !_lettersReady
                        ? const SizedBox.expand()
                        : Figures.has('hello')
                        ? const Column(
                            children: [
                              Expanded(flex: 2, child: _Logo(rows: ['panto'])),
                              Expanded(flex: 7, child: Figure('hello')),
                            ],
                          )
                        : const Column(
                            children: [
                              Expanded(flex: 5, child: _Logo(rows: ['panto'])),
                              Expanded(flex: 6, child: _Crowd()),
                            ],
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
                    child: _MixButton(onPressed: _open),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
                    child: Row(
                      children: [
                        Expanded(child: _GameCard(GameMode.hush, 'Psst!', onTap: _open)),
                        const SizedBox(width: 10),
                        Expanded(child: _GameCard(GameMode.wavelength, 'Skala raten', onTap: _open)),
                        const SizedBox(width: 10),
                        Expanded(child: _GameCard(GameMode.pokerface, 'Wer lügt?', onTap: _open)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Die Runde schaut über den Rand von „Spielen“. Wer schon Namen eingegeben
/// hat, sieht hier die eigenen Leute.
class _Crowd extends StatelessWidget {
  const _Crowd();

  static const _cast = [
    Look(skin: 2, hair: 'curls', tone: 0),
    Look(skin: 0, hair: 'long', tone: 3, extra: 'glasses'),
    Look(skin: 4, hair: 'cap', tone: 6),
    Look(skin: 1, hair: 'short', tone: 1, extra: 'beard'),
    Look(skin: 3, hair: 'buns', tone: 5),
  ];

  /// Mitte, Kinn über dem Knopf und Größe, von hinten nach vorn.
  static const _spots = [(.33, .29, .5), (.67, .29, .5), (.215, 0, .5), (.785, 0, .5), (.5, .01, .56)];

  @override
  Widget build(BuildContext context) {
    final names = PlayerNames().names;
    final looks = [for (final n in names.take(5)) PlayerNames().lookOf(n)];
    for (final l in _cast) {
      if (looks.length < 5) looks.add(l);
    }
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final w = min(box.maxWidth, box.maxHeight * 1.6), left = (box.maxWidth - w) / 2;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (i, (x, y, size)) in _spots.indexed)
                Positioned(
                  left: left + w * (x - size / 2),
                  bottom: w * (y - size * .21),
                  child: Toy(
                    entrance: Duration(milliseconds: 450 + 90 * i),
                    child: Head(looks[4 - i], size: w * size, disc: false, mood: i.isEven ? Mood.happy : Mood.smile),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Der Mix ist das normale Spiel, deshalb liegen seine Würfel auf dem Knopf.
class _MixButton extends StatelessWidget {
  const _MixButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.center,
    children: [
      PillButton(label: 'Spielen', height: 84, fontSize: 29, onPressed: onPressed),
      Positioned(left: 12, child: IgnorePointer(child: Prop(GameMode.mix.name, size: 74))),
    ],
  );
}

/// Die anderen Spiele stehen für sich, jedes in seiner Farbe.
class _GameCard extends StatelessWidget {
  const _GameCard(this.mode, this.subtitle, {required this.onTap});

  final GameMode mode;
  final String subtitle;
  final void Function(GameMode) onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${mode.label}. ${mode.tagline}',
    excludeSemantics: true,
    child: Material(
      color: mode.color,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => onTap(mode),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
          child: Column(
            children: [
              IgnorePointer(child: Prop(mode.name, size: 58)),
              const SizedBox(height: 4),
              for (final (text, size, weight) in [
                (mode.label, 16.5, FontWeight.w700),
                (subtitle, 14.0, FontWeight.w500),
              ])
                SizedBox(
                  height: size * 1.25,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      text,
                      maxLines: 1,
                      style: pantoText(fontSize: size, fontWeight: weight, color: mode.on, height: 1.2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Die Buchstaben fallen beim Start an ihren Platz und federn beim Antippen.
class _Logo extends StatelessWidget {
  const _Logo({this.rows});

  final List<String>? rows;

  static const _tilt = [-.05, .06, .05, -.09, -.04];

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: 'Panto',
    child: ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final rows = this.rows ?? (box.maxHeight > box.maxWidth * 1.12 ? ['pa', 'nt', 'o'] : ['pan', 'to']);
          final perRow = rows.map((r) => r.length).reduce(max);
          final cell = min(box.maxWidth * .94 / perRow, box.maxHeight * .98 / rows.length);
          var i = 0;
          return Transform.translate(
            // Die Buchstaben liegen im Bild etwas links, wegen des Schattens.
            offset: Offset(cell * .1, 0),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final row in rows)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [for (final c in row.split('')) _letter(c, i++, cell)],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _letter(String c, int i, double cell) => Toy(
    entrance: Duration(milliseconds: 90 * i),
    child: Transform.rotate(
      angle: _tilt[i],
      child: SizedBox.square(
        dimension: cell,
        child: OverflowBox(
          maxWidth: cell * 2.02,
          maxHeight: cell * 2.02,
          child: Image(image: Prop.image('letter_$c'), width: cell * 2.02, filterQuality: FilterQuality.medium),
        ),
      ),
    ),
  );
}
