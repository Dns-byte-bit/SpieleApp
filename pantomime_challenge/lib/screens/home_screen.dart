import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../game/game_mode.dart';
import '../ui/figure.dart';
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
  static final _single = GameMode.mixable;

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
                        : const _Logo(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
                    child: _MixButton(onPressed: _open),
                  ),
                  Text(
                    'Oder nur eine Art spielen',
                    style: pantoText(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                  SizedBox(
                    height: 116,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      scrollDirection: Axis.horizontal,
                      itemCount: _single.length,
                      itemBuilder: (_, i) => _ModeItem(_single[i], onTap: () => _open(_single[i])),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 6, 22, 14),
                    child: _WavelengthCard(onTap: () => _open(GameMode.wavelength)),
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

/// Wavelength ist ein zweites, eigenes Spiel und steht deshalb für sich.
class _WavelengthCard extends StatelessWidget {
  const _WavelengthCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const mode = GameMode.wavelength;
    return Semantics(
      button: true,
      label: 'Zweites Spiel: ${mode.label}. ${mode.tagline}',
      excludeSemantics: true,
      child: Material(
        color: mode.color,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 18, 10),
            child: Row(
              children: [
                IgnorePointer(child: Prop(mode.name, size: 60)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mode.label,
                        style: pantoText(fontSize: 21, fontWeight: FontWeight.w700, color: mode.on, height: 1.15),
                      ),
                      Text(
                        'Das zweite Spiel: Skala raten',
                        style: pantoText(fontSize: 15, color: mode.on, height: 1.2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final row in rows)
                  Row(mainAxisSize: MainAxisSize.min, children: [for (final c in row.split('')) _letter(c, i++, cell)]),
              ],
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

class _ModeItem extends StatelessWidget {
  const _ModeItem(this.mode, {required this.onTap});

  final GameMode mode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${mode.label}. ${mode.tagline}',
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      highlightColor: Colors.black.withValues(alpha: .08),
      hoverColor: Colors.transparent,
      child: SizedBox(
        width: 104,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Prop(mode.name, size: 82),
            const SizedBox(height: 4),
            Text(
              mode.label,
              maxLines: 1,
              style: pantoText(fontSize: 17, fontWeight: FontWeight.w700, height: 1.1, color: Colors.white),
            ),
          ],
        ),
      ),
    ),
  );
}
