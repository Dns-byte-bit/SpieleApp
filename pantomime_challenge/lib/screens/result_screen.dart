import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../game/game.dart';
import '../game/game_mode.dart';
import '../services/game_recorder.dart';
import '../ui/figure.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../utils/vibration_helper.dart';
import 'home_screen.dart';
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
      pantoRoute(next.settings.mode == GameMode.wavelength ? WavelengthScreen(game: next) : PlayScreen(game: next)),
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
      backgroundColor: PantoColors.cobalt,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: SpotlightPainter(center: Alignment(0, -.4))),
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
                            if (Figures.has('win')) const Expanded(child: Figure('win')),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : .5, end: 1),
                              duration: const Duration(milliseconds: 600),
                              curve: Curves.elasticOut,
                              builder: (_, v, child) => Transform.scale(scale: v, child: child),
                              child: SizedBox(
                                height: 170,
                                width: double.infinity,
                                child: Center(child: BigWord(title, max: 76, color: Colors.white)),
                              ),
                            ),
                            Text(
                              winners.length == 1 ? 'gewinnt!' : 'Gleich viele Punkte',
                              style: pantoText(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ScoreList(game.ranking, highlight: winners),
                      const SizedBox(height: 12),
                      ChunkyButton(label: 'Nochmal', height: 72, fontSize: 28, onPressed: _again),
                      TextButton(
                        onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                        child: Text(
                          'Anderes Spiel',
                          style: pantoText(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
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
              colors: const [PantoColors.yellow, PantoColors.coral, Colors.white, Color(0xFF4FD1A5)],
            ),
          ),
        ],
      ),
    );
  }
}
