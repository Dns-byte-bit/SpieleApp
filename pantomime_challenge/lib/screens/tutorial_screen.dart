import 'package:flutter/material.dart';

import '../game/game_mode.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// So geht’s: alle Spiele auf einer Seite.
class TutorialScreen extends StatelessWidget {
  const TutorialScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: PantoColors.backstage,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Row(
                children: [
                  RoundIcon(Icons.arrow_back_rounded, label: 'Zurück', onPressed: () => Navigator.pop(context)),
                  const SizedBox(width: 8),
                  Text(
                    'So geht’s',
                    style: pantoText(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const _Rules(
                mode: GameMode.mix,
                title: 'Begriffe raten',
                steps: [
                  'Eine Person nimmt das Handy. Nur sie sieht den Begriff.',
                  'Sie zeigt, malt, umschreibt oder macht Geräusche. Was dran ist, steht über dem Begriff.',
                  'Ihr Team rät, bis die Zeit um ist. Jeder Treffer bringt eure Figur ein Feld weiter.',
                  'Kommt ein Team am Tempel an, dürfen die anderen noch einmal. Wer am weitesten ist, gewinnt.',
                ],
              ),
              const SizedBox(height: 16),
              const _Rules(
                mode: GameMode.hush,
                title: 'Sag es nicht!',
                steps: [
                  'Das Handy geht herum, jeder sieht heimlich sein verbotenes Wort. Einer hat ein anderes. Niemand weiß, wer.',
                  'Das Handy stellt eine Frage. Reihum antwortet jeder schnell mit einem Wort, und zwar jeder mit einem anderen.',
                  'Sag nie dein verbotenes Wort. Sagt es jemand anders, hat er wohl ein anderes Wort als du.',
                  'Vielleicht bist aber auch du der eine. Achte darauf, wie die anderen schauen. Verratet eure Wörter nicht.',
                  'Nach drei Fragen, oder wenn jemand „PANTO!“ ruft, zeigen alle auf eine Person.',
                  'Erwischt: alle anderen bekommen 1 Punkt. Sonst bekommt der eine 2 Punkte.',
                ],
              ),
              const SizedBox(height: 16),
              const _Rules(
                mode: GameMode.wavelength,
                title: 'Wavelength',
                steps: [
                  'Eine Person sieht eine Skala, zum Beispiel von Kalt bis Heiß, und tippt etwas dazu ein: „Badewanne“.',
                  'Sie stellt den Zeiger heimlich dorthin, wo das für sie liegt, und tippt auf „Verdecken“.',
                  'Ihr Team sieht den Begriff und stellt den Zeiger ein. Je näher, desto mehr Punkte, höchstens 3.',
                  'Nach der letzten Runde gewinnt das Team mit den meisten Punkten.',
                ],
              ),
              const SizedBox(height: 16),
              const _Rules(
                mode: GameMode.pokerface,
                title: 'Pokerface',
                steps: [
                  'Du siehst heimlich eine Zahl von 1 bis 100. Sag laut eine Zahl, die höher ist als die letzte. Lügen ist erlaubt.',
                  'Glauben dir alle, gib das Handy weiter. Der Nächste muss noch höher gehen.',
                  'Wer nicht glaubt, ruft „PANTO!“. Das darf jeder, bis der Nächste auf seine Zahl schaut.',
                  'Hast du mehr gesagt, als du hattest, verlierst du ein Herz. Sonst verliert es, wer gerufen hat.',
                  'Nach der 100 geht es nicht höher, dann muss jemand rufen. Wer als Letzter noch ein Herz hat, gewinnt.',
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Rules extends StatelessWidget {
  const _Rules({required this.mode, required this.title, required this.steps});

  final GameMode mode;
  final String title;
  final List<String> steps;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
    decoration: BoxDecoration(color: mode.color, borderRadius: BorderRadius.circular(28)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: pantoText(fontSize: 27, fontWeight: FontWeight.w900, color: mode.on),
              ),
            ),
            Prop(mode.name, size: 76),
          ],
        ),
        for (final (i, step) in steps.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '${i + 1}',
                    style: pantoText(fontSize: 20, fontWeight: FontWeight.w900, color: mode.on, height: 1.2),
                  ),
                ),
                Expanded(
                  child: Text(step, style: pantoText(fontSize: 18, color: mode.on)),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
