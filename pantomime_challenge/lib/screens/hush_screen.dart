import 'dart:async';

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

/// „Sag es nicht!“: Handy herumgeben, zwei Minuten fragen und antworten, dann
/// auf den zeigen, der das verbotene Wort nicht kannte.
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

  Timer? _clock;
  int _left = HushGame.seconds;

  /// Das Wort ist gefallen, sonst war die Zeit um.
  bool _slipped = false;

  HushGame get game => widget.game;
  static const _fg = Colors.white;

  bool get _small => MediaQuery.sizeOf(context).height < 700;

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _leave() async {
    _clock?.cancel();
    if (await confirmLeave(context)) {
      if (mounted) Navigator.pop(context);
    } else if (mounted && _step == _Step.talk) {
      _run();
    }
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
        _left = HushGame.seconds;
      } else {
        _holder++;
      }
    });
    if (!last) return;
    SoundHelper.play(Sfx.start);
    _run();
  }

  void _run() {
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = _left - 1;
      if (left > 0) {
        if (left <= 5) SoundHelper.play(Sfx.tick);
        setState(() => _left = left);
      } else {
        SoundHelper.play(Sfx.timeup);
        _vote(slipped: false);
      }
    });
  }

  void _vote({required bool slipped}) {
    _clock?.cancel();
    VibrationHelper.mediumImpact();
    setState(() {
      _slipped = slipped;
      _step = _Step.vote;
    });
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
    step: (_step, _holder),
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
      _button('PANTO! Wort gefallen', () {
        SoundHelper.play(Sfx.right);
        _vote(slipped: true);
      }),
      const SizedBox(height: 10),
      _quiet('Jetzt abstimmen', () => _vote(slipped: false)),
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
      _text('${game.starter.name} fragt zuerst:'),
      _title(game.question, height: _small ? 110 : 170, max: 44),
      Semantics(
        button: true,
        child: InkWell(
          onTap: () => setState(game.nextQuestion),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              'Andere Frage',
              style: pantoText(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _fg,
              ).copyWith(decoration: TextDecoration.underline, decorationColor: _fg),
            ),
          ),
        ),
      ),
      SizedBox(height: _small ? 2 : 20),
      _title('${_left ~/ 60}:${'${_left % 60}'.padLeft(2, '0')}', height: _small ? 52 : 90, max: _small ? 48 : 80),
      SizedBox(height: _small ? 4 : 20),
      _text('Wer antwortet, fragt den Nächsten, egal was. Wer das Wort hört, ruft „PANTO!“'),
    ],
    _Step.vote => [
      _title('Wer kannte das Wort nicht?', height: _small ? 80 : 110),
      const SizedBox(height: 4),
      _text(
        _slipped
            ? 'Vorsicht, jeder kann sich verplappern. Bei drei zeigen alle auf jemanden.'
            : 'Bei drei zeigen alle auf jemanden.',
      ),
      const SizedBox(height: 18),
      HeadGrid(
        people: [for (final p in game.players) (p.name, p.look)],
        color: _fg,
        onTap: (i) => _accuse(game.players[i]),
      ),
    ],
    _Step.result => [
      _face(game.clueless, size: _small ? 80 : 130, mood: game.found ? Mood.shock : Mood.happy, masked: true),
      const SizedBox(height: 6),
      _title(
        game.found ? 'Erwischt! Es war ${game.clueless.name}' : 'Reingelegt! Es war ${game.clueless.name}',
        height: _small ? 80 : 110,
      ),
      const SizedBox(height: 4),
      _text('Verboten war „${game.word}“.'),
      const SizedBox(height: 4),
      _text(
        game.found
            ? 'Alle anderen bekommen ${HushGame.foundPoints} Punkt.'
            : '${game.clueless.name} bekommt ${HushGame.hiddenPoints} Punkte.',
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
    final p = game.players[_holder], clueless = p == game.clueless;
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
            _note(clueless ? 'Du kennst das Wort nicht' : 'Sag nicht'),
            Expanded(
              child: Center(child: BigWord(clueless ? '???' : game.word, max: _small ? 44 : 64)),
            ),
            _note(clueless ? 'Lass dir nichts anmerken.' : 'Einer kennt es nicht. Finde ihn!'),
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
