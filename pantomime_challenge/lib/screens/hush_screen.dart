import 'package:flutter/material.dart';

import '../game/game_mode.dart';
import '../game/hush_game.dart';
import '../services/game_recorder.dart';
import '../ui/head.dart';
import '../ui/prop.dart';
import '../ui/solo.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../utils/sound_helper.dart';
import '../utils/vibration_helper.dart';

enum _Step { deal, talk, vote, result, end }

/// „Sag es nicht!“: Handy herumgeben, reihum auf drei Fragen antworten, dann auf
/// den zeigen, der ein anderes Wort hatte.
class HushScreen extends StatefulWidget {
  const HushScreen({super.key, required this.game});

  final HushGame game;

  @override
  State<HushScreen> createState() => _HushScreenState();
}

class _HushScreenState extends State<HushScreen> {
  _Step _step = _Step.deal;

  /// Wer gerade das Handy hat.
  int _holder = 0;
  bool _open = false, _seen = false;

  HushGame get game => widget.game;
  static const _fg = Colors.white;

  bool get _small => MediaQuery.sizeOf(context).height < 700;

  Future<void> _leave() async {
    if (await confirmLeave(context) && mounted) Navigator.pop(context);
  }

  void _restart() => setState(() {
    game.deal();
    _holder = 0;
    _open = _seen = false;
  });

  void _flip() {
    VibrationHelper.lightImpact();
    setState(() {
      _open = !_open;
      _seen = true;
    });
  }

  void _pass() {
    final last = _holder == game.players.length - 1;
    setState(() {
      _open = _seen = false;
      if (last) {
        _step = _Step.talk;
      } else {
        _holder++;
      }
    });
    if (last) SoundHelper.play(Sfx.start);
  }

  void _vote() {
    SoundHelper.play(Sfx.right);
    VibrationHelper.mediumImpact();
    setState(() => _step = _Step.vote);
  }

  void _accuse(HushPlayer? p) {
    setState(() {
      game.accuse(p);
      _step = _Step.result;
    });
    SoundHelper.play(game.found ? Sfx.right : Sfx.foul);
    VibrationHelper.mediumImpact();
  }

  void _next() => setState(() {
    game.nextRound();
    _holder = 0;
    _step = _Step.deal;
  });

  void _finish() {
    recordHush(game);
    SoundHelper.play(Sfx.win);
    setState(() => _step = _Step.end);
  }

  void _again() => Navigator.pushReplacement(context, pantoRoute(HushScreen(game: game.again())));

  @override
  Widget build(BuildContext context) => SoloFrame(
    color: GameMode.hush.color,
    title: _step == _Step.end ? null : 'Runde ${game.round}',
    step: (_step, _holder, game.questionNumber),
    onLeave: _leave,
    onRefresh: _step == _Step.deal ? _restart : null,
    refreshLabel: 'Neues Wort',
    buttons: _buttons(),
    children: _body(),
  );

  Widget _button(String label, VoidCallback? onPressed) =>
      PillButton(label: label, height: 76, fontSize: 25, onPressed: onPressed);

  Widget _quiet(String label, VoidCallback onPressed) =>
      PillButton.quiet(label: label, height: 60, on: _fg, onPressed: onPressed);

  List<Widget> _buttons() => switch (_step) {
    _Step.deal => [
      _button(_holder == game.players.length - 1 ? 'Alle haben geschaut' : 'Weitergeben', _seen ? _pass : null),
    ],
    _Step.talk => [
      _button(
        game.lastQuestion ? 'Jetzt abstimmen' : 'Nächste Frage',
        game.lastQuestion ? _vote : () => setState(game.nextQuestion),
      ),
      const SizedBox(height: 10),
      if (game.lastQuestion) const SizedBox(height: 60) else _quiet('PANTO! Ich weiß, wer es ist', _vote),
    ],
    _Step.vote => [_quiet('Wir sind uns nicht einig', () => _accuse(null))],
    _Step.result => [_button('Nächste Runde', _next), const SizedBox(height: 10), _quiet('Fertig', _finish)],
    _Step.end => [
      _button('Nochmal', _again),
      const SizedBox(height: 10),
      _quiet('Zum Start', () => Navigator.popUntil(context, (r) => r.isFirst)),
    ],
  };

  Widget _title(String text, {double height = 96, double max = 56}) => SizedBox(
    height: height,
    width: double.infinity,
    child: Center(
      child: BigWord(text, max: max, color: _fg),
    ),
  );

  Widget _text(String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: _fg),
  );

  Widget _face(HushPlayer p, {required double size, Mood mood = Mood.smile, bool masked = false}) => Toy(
    child: Head(p.look, size: size, mood: mood, masked: masked),
  );

  List<Widget> _body() => switch (_step) {
    _Step.deal => _deal(),
    _Step.talk => [
      _text('Frage ${game.questionNumber} von ${game.questions.length}'),
      _title(game.question, height: _small ? 130 : 190, max: 48),
      SizedBox(height: _small ? 8 : 20),
      _face(game.starter, size: _small ? 72 : 110),
      const SizedBox(height: 8),
      _text('${game.starter.name} fängt an. Reihum sagt jeder ein Wort, und zwar jeder ein anderes.'),
    ],
    _Step.vote => [
      _title('Wer hat ein anderes Wort?', height: _small ? 80 : 110),
      const SizedBox(height: 4),
      _text('Redet darüber. Bei drei zeigen alle auf jemanden.'),
      const SizedBox(height: 18),
      HeadGrid(
        people: [for (final p in game.players) (p.name, p.look)],
        color: _fg,
        onTap: (i) => _accuse(game.players[i]),
      ),
    ],
    _Step.result => [
      _face(game.odd, size: _small ? 80 : 130, mood: game.found ? Mood.shock : Mood.happy, masked: true),
      const SizedBox(height: 6),
      _title(
        game.found ? 'Erwischt! Es war ${game.odd.name}' : 'Reingelegt! Es war ${game.odd.name}',
        height: _small ? 80 : 110,
      ),
      const SizedBox(height: 4),
      _text('Verboten war „${game.word}“, bei ${game.odd.name} „${game.oddWord}“.'),
      const SizedBox(height: 4),
      _text(
        game.found
            ? 'Alle anderen bekommen ${HushGame.foundPoints} Punkt.'
            : '${game.odd.name} bekommt ${HushGame.hiddenPoints} Punkte.',
      ),
      const SizedBox(height: 14),
      _scores(),
    ],
    _Step.end => [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          for (final p in game.winners.take(3))
            _face(p, mood: Mood.happy, size: game.winners.length == 1 ? (_small ? 130 : 180) : (_small ? 80 : 104)),
        ],
      ),
      const SizedBox(height: 10),
      _title(switch (game.winners) {
        [final p] => '${p.name} gewinnt',
        [final a, final b] => '${a.name} und ${b.name} gewinnen',
        _ => 'Unentschieden',
      }),
      const SizedBox(height: 16),
      _scores(),
    ],
  };

  List<Widget> _deal() {
    final p = game.players[_holder];
    return [
      _title(p.name, height: _small ? 60 : 72),
      SizedBox(height: _small ? 4 : 8),
      _text(_seen ? 'Merk es dir und gib weiter.' : 'Nur du darfst schauen.'),
      SizedBox(height: _small ? 2 : 8),
      PeekCard(
        look: p.look,
        open: _open,
        seen: _seen,
        onTap: _flip,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _note('Sag auf keinen Fall'),
            Expanded(
              child: Center(child: BigWord(game.wordOf(p), max: _small ? 44 : 64)),
            ),
            _note('Einer hat ein anderes Wort.'),
          ],
        ),
      ),
    ];
  }

  Widget _note(String text) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      style: pantoText(fontSize: 18, fontWeight: FontWeight.w700, color: PantoColors.ink),
    ),
  );

  Widget _scores() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    decoration: BoxDecoration(color: const Color(0x38000000), borderRadius: BorderRadius.circular(28)),
    child: Column(
      children: [
        for (final p in game.ranking)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Head(p.look, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    p.name,
                    style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: _fg),
                  ),
                ),
                Text(
                  p.score == 1 ? '1 Punkt' : '${p.score} Punkte',
                  style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: _fg),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
