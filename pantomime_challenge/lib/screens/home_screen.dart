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

  void _open([GameMode? mode]) => Navigator.push(context, pantoRoute(SetupScreen(mode: mode)));

  Future<void> _share() => Share.share(
    'Panto – das Partyspiel mit Pantomime, Zeichnen, Tabu und mehr!\n'
    'Hol dir die App: https://panto.app.link/invite',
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
                  SizedBox(
                    height: 122,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      scrollDirection: Axis.horizontal,
                      itemCount: GameMode.values.length,
                      itemBuilder: (_, i) => _ModeItem(GameMode.values[i], onTap: () => _open(GameMode.values[i])),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
                    child: PillButton(label: 'Spielen', height: 76, fontSize: 25, onPressed: _open),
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
