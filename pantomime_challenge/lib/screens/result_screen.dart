import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../game/game.dart';
import '../services/game_recorder.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../utils/sound_helper.dart';
import '../utils/vibration_helper.dart';
import 'play_screen.dart';
import 'wavelength_screen.dart';

/// Siegerbild mit Endstand.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.game});

  final Game game;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final _confetti = ConfettiController(duration: const Duration(milliseconds: 1400));

  Game get game => widget.game;

  @override
  void initState() {
    super.initState();
    recordGame(game).catchError((Object e) => debugPrint('Statistik nicht gespeichert: $e'));
    VibrationHelper.heavyImpact();
    SoundHelper.play(Sfx.win);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MediaQuery.disableAnimationsOf(context)) _confetti.play();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _again() {
    final next = Game(teams: [for (final t in game.teams) Team(t.name, t.colorIndex)], settings: game.settings);
    Navigator.pushReplacement(
      context,
      pantoRoute(next.settings.mode.usesMap ? PlayScreen(game: next) : WavelengthScreen(game: next)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final winners = game.winners;
    final title = winners.length == 1
        ? winners.single.name
        : winners.length == game.teams.length
        ? 'Unentschieden'
        : winners.map((t) => t.name).join(' und ');
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Stage(color: PantoColors.orange, child: SizedBox.expand()),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              flex: 5,
                              child: LayoutBuilder(
                                builder: (_, box) => Toy(
                                  entrance: Duration.zero,
                                  child: Prop('win', size: box.biggest.shortestSide.clamp(0, 340)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Flexible(
                              flex: 3,
                              child: SizedBox(
                                height: 130,
                                width: double.infinity,
                                child: Center(child: BigWord(title, max: 60, color: Colors.white)),
                              ),
                            ),
                            Text(
                              winners.length == 1
                                  ? 'gewinnt!'
                                  : game.settings.mode.usesMap
                                  ? 'Gleich weit gekommen'
                                  : 'Gleich viele Punkte',
                              style: pantoText(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ScoreList(
                        game.ranking,
                        highlight: winners,
                        unit: game.settings.mode.usesMap ? ('Feld', 'Felder') : ('Punkt', 'Punkte'),
                      ),
                      const SizedBox(height: 12),
                      PillButton(label: 'Nochmal', height: 76, fontSize: 25, onPressed: _again),
                      TextButton(
                        onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                        child: Text(
                          'Anderes Spiel',
                          style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 18,
              gravity: .25,
              colors: const [PantoColors.yellow, Color(0xFFE62F7F), Colors.white, Color(0xFF2FC0EA)],
            ),
          ),
        ],
      ),
    );
  }
}
