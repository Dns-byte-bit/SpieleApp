import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../game/game_mode.dart';
import '../ui/figure.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'settings_screen.dart';
import 'setup_screen.dart';

/// Startbildschirm: Logo, Figur, Spielen, Modi.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _open([GameMode? mode]) => Navigator.push(context, pantoRoute(SetupScreen(mode: mode)));

  Future<void> _share() => Share.share(
    'Panto – das Partyspiel mit Pantomime, Zeichnen, Tabu und mehr!\n'
    'Hol dir die App: https://panto.app.link/invite',
    subject: 'Lass uns Panto spielen!',
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: PantoColors.cobalt,
    body: Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: SpotlightPainter())),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RoundIcon(Icons.ios_share_rounded, label: 'Freunde einladen', onPressed: _share),
                        RoundIcon(
                          Icons.settings_rounded,
                          label: 'Einstellungen',
                          onPressed: () => Navigator.push(context, pantoRoute(const SettingsScreen())),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Figures.has('hello')
                        ? const Column(
                            children: [
                              Expanded(flex: 3, child: _Logo()),
                              Expanded(flex: 8, child: Figure('hello')),
                            ],
                          )
                        : const _Logo(),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ChunkyButton(label: 'Spielen', height: 76, fontSize: 30, onPressed: _open),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 132,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      scrollDirection: Axis.horizontal,
                      itemCount: GameMode.values.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => _ModeTile(GameMode.values[i], onTap: () => _open(GameMode.values[i])),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 28),
    child: Center(child: FittedBox(child: Extruded('Panto', fontSize: 140))),
  );
}

class _ModeTile extends StatelessWidget {
  const _ModeTile(this.mode, {required this.onTap});

  final GameMode mode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${mode.label}. ${mode.tagline}',
    excludeSemantics: true,
    child: Material(
      color: mode == GameMode.pantomime ? const Color(0xFF4C68FF) : mode.color,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 116,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                  child: LayoutBuilder(builder: (_, box) => ModeEmblem(mode, size: box.biggest.shortestSide)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 11),
                child: Text(
                  mode.label,
                  maxLines: 1,
                  style: pantoText(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    color: mode.dark ? Colors.white : PantoColors.ink,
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

/// Weicher Lichtkegel hinter der Figur, für Tiefe ohne Muster.
class SpotlightPainter extends CustomPainter {
  const SpotlightPainter({this.center = const Alignment(0, -.12)});

  final Alignment center;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: center,
          radius: .85,
          colors: [Colors.white.withValues(alpha: .20), Colors.white.withValues(alpha: 0)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(SpotlightPainter old) => old.center != center;
}
