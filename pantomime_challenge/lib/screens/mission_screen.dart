import 'package:flutter/material.dart';

import '../game/game_mode.dart';
import '../game/mission_game.dart';
import '../services/game_recorder.dart';
import '../ui/head.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../utils/sound_helper.dart';
import '../utils/vibration_helper.dart';

enum _Step { deal, talk, who, check, result, end }

/// Geheimauftrag: Das Handy geht einmal herum, danach liegt es weg, bis jemand
/// „Panto!“ ruft.
class MissionScreen extends StatefulWidget {
  const MissionScreen({super.key, required this.game});

  final MissionGame game;

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {
  _Step _step = _Step.deal;

  /// Wer das Handy gerade hat.
  int _at = 0;

  /// Karte aufgedeckt, und ob sie es schon einmal war.
  bool _open = false, _seen = false;

  /// Wer „Panto!“ gerufen hat.
  MissionPlayer? _caller;

  MissionGame get game => widget.game;
  static const _fg = Colors.white;

  bool get _small => MediaQuery.sizeOf(context).height < 700;

  Future<void> _leave() async {
    if (await confirmLeave(context) && mounted) Navigator.pop(context);
  }

  void _dealAgain() {
    _step = _Step.deal;
    _at = 0;
    _open = _seen = false;
  }

  void _flip() {
    VibrationHelper.lightImpact();
    setState(() {
      _open = !_open;
      _seen = true;
    });
  }

  void _pass() => setState(() {
    _open = _seen = false;
    if (++_at == game.players.length) _step = _Step.talk;
  });

  void _go(_Step s) => setState(() => _step = s);

  void _judge(bool done) {
    final p = _caller!;
    SoundHelper.play(done ? Sfx.goal : Sfx.foul);
    VibrationHelper.mediumImpact();
    setState(() {
      if (done) {
        game.success(p);
      } else {
        game.fail(p);
      }
      _step = done || game.active.isEmpty ? _Step.result : _Step.talk;
    });
  }

  void _finish() {
    recordMission(game);
    SoundHelper.play(Sfx.win);
    _go(_Step.end);
  }

  void _again() => Navigator.pushReplacement(context, pantoRoute(MissionScreen(game: game.again())));

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == _Step.end,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      body: Stage(
        color: GameMode.mission.color,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  children: [
                    if (_step != _Step.end) _bar(),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) => SingleChildScrollView(
                          key: ValueKey((_step, _at)),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: box.maxHeight),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: _body()),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._buttons(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _bar() => Row(
    children: [
      RoundIcon(Icons.pause_rounded, label: 'Pause', onPressed: _leave),
      Expanded(child: _text('Runde ${game.round}')),
      if (_step == _Step.deal || _step == _Step.talk)
        RoundIcon(
          Icons.refresh_rounded,
          label: 'Neue Aufträge',
          onPressed: () => setState(() {
            game.deal();
            _dealAgain();
          }),
        )
      else
        const SizedBox(width: 48),
    ],
  );

  Widget _button(String label, VoidCallback? onPressed) =>
      PillButton(label: label, height: 76, fontSize: 25, onPressed: onPressed);

  Widget _quiet(String label, VoidCallback onPressed) =>
      PillButton.quiet(label: label, height: 60, on: _fg, onPressed: onPressed);

  List<Widget> _buttons() => switch (_step) {
    _Step.deal => [
      _button(_at + 1 < game.players.length ? 'Weitergeben' : 'Alle haben geschaut', _seen ? _pass : null),
    ],
    _Step.talk => [
      _button('PANTO!', () {
        SoundHelper.play(Sfx.right);
        VibrationHelper.mediumImpact();
        _go(_Step.who);
      }),
      const SizedBox(height: 10),
      _quiet('Keiner schafft es', () => _go(_Step.result)),
    ],
    _Step.who => [_quiet('Doch nicht', () => _go(_Step.talk))],
    _Step.check => [
      _button('Ja, geschafft', () => _judge(true)),
      const SizedBox(height: 10),
      _quiet('Nein, das zählt nicht', () => _judge(false)),
    ],
    _Step.result when game.finished => [_button('Zum Sieger', _finish)],
    _Step.result => [
      _button(
        'Nächste Runde',
        () => setState(() {
          game.nextRound();
          _dealAgain();
        }),
      ),
      const SizedBox(height: 10),
      _quiet('Fertig', _finish),
    ],
    _Step.end => [
      _button('Nochmal', _again),
      const SizedBox(height: 10),
      _quiet('Zum Start', () => Navigator.popUntil(context, (r) => r.isFirst)),
    ],
  };

  Widget _title(String text, {double height = 96}) => SizedBox(
    height: height,
    width: double.infinity,
    child: Center(child: BigWord(text, max: 56, color: _fg)),
  );

  Widget _text(String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: _fg),
  );

  Widget _head(MissionPlayer p, {double? size, Mood mood = Mood.smile, bool masked = false}) => Toy(
    child: Head(p.look, size: size ?? (_small ? 104 : 150), mood: mood, masked: masked),
  );

  List<Widget> _body() => switch (_step) {
    _Step.deal => _deal(),
    _Step.talk => [
      _title(game.question, height: _small ? 150 : 210),
      const SizedBox(height: 4),
      TextButton(
        onPressed: () => setState(game.nextQuestion),
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        child: Text(
          'Andere Frage',
          style: pantoText(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _fg,
          ).copyWith(decoration: TextDecoration.underline, decorationColor: _fg, decorationThickness: 1.6),
        ),
      ),
      SizedBox(height: _small ? 8 : 28),
      _text('Handy weg und reden. Auftrag geschafft? Ruf laut „PANTO!“'),
      const SizedBox(height: 10),
      _text('Errät dein Ziel vorher deinen Auftrag, bist du raus. Raten darf jeder nur einmal.'),
    ],
    _Step.who => [
      _title('Wer war’s?', height: 72),
      const SizedBox(height: 4),
      _text('Tippt auf die Person, die gerufen hat.'),
      const SizedBox(height: 18),
      HeadGrid(
        people: [for (final p in game.active) (p.name, p.look)],
        color: _fg,
        onTap: (i) => setState(() {
          _caller = game.active[i];
          _step = _Step.check;
        }),
      ),
    ],
    _Step.check => [
      _head(_caller!, masked: true),
      const SizedBox(height: 10),
      _text('Der Auftrag von ${_caller!.name}:'),
      const SizedBox(height: 4),
      _title(_caller!.order, height: _small ? 120 : 170),
      const SizedBox(height: 8),
      _text('Hat das geklappt?'),
    ],
    _Step.result => _result(),
    _Step.end => [
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (final p in _first)
            _head(
              p,
              mood: Mood.happy,
              size: switch (_first.length) {
                1 => _small ? 130 : 180,
                2 => 120,
                _ => 64,
              },
            ),
        ],
      ),
      const SizedBox(height: 10),
      _title(_winners),
      const SizedBox(height: 16),
      _panel([for (final p in game.ranking) _scoreRow(p)]),
    ],
  };

  List<MissionPlayer> get _first {
    final best = game.ranking.first.score;
    return [
      for (final p in game.players)
        if (p.score == best) p,
    ];
  }

  String get _winners {
    final first = _first;
    return switch (first.length) {
      1 => '${first.single.name} gewinnt',
      2 => '${first[0].name} und ${first[1].name} gewinnen',
      _ => 'Gleichstand',
    };
  }

  /// Karte zum Anschauen. Wer daneben sitzt, sieht nur den eigenen Kopf des
  /// Spielers über dem Rand, nie das Ziel.
  List<Widget> _deal() {
    final p = game.players[_at];
    final head = _small ? 92.0 : 170.0, peek = head * .74;
    return [
      _title(p.name, height: 72),
      const SizedBox(height: 4),
      _text(_open ? 'Merk es dir und gib weiter.' : 'Nur du darfst schauen.'),
      SizedBox(height: _small ? 2 : 8),
      SizedBox(
        height: peek,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: head,
          child: Head(p.look, size: head, disc: false),
        ),
      ),
      Material(
        color: PantoColors.paper,
        borderRadius: BorderRadius.circular(32),
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: _flip,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: SizedBox(height: _small ? 172 : 244, width: double.infinity, child: _open ? _order(p) : _cover()),
          ),
        ),
      ),
    ];
  }

  Widget _cover() => Semantics(
    button: true,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.touch_app_rounded, size: 56, color: PantoColors.ink),
        const SizedBox(height: 10),
        Text(
          _seen ? 'Nochmal anschauen' : 'Antippen zum Anschauen',
          textAlign: TextAlign.center,
          style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
        ),
      ],
    ),
  );

  Widget _order(MissionPlayer p) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Head(p.target.look, size: _small ? 44 : 60),
          const SizedBox(width: 10),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Bring ${p.target.name} dazu,',
                style: pantoText(fontSize: 21, fontWeight: FontWeight.w700, color: PantoColors.ink),
              ),
            ),
          ),
        ],
      ),
      Expanded(child: Center(child: BigWord('${p.mission}.', max: 38))),
      TextButton(
        onPressed: () => setState(() => game.swapMission(p)),
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        child: Text(
          'Anderer Auftrag',
          style: pantoText(fontWeight: FontWeight.w700, color: PantoColors.muted),
        ),
      ),
    ],
  );

  List<Widget> _result() {
    final w = game.winner;
    return [
      if (w != null) ...[
        _head(w, size: _small ? 88 : 130, mood: Mood.happy, masked: true),
        _title('Punkt für ${w.name}!', height: _small ? 56 : 72),
      ] else
        _title('Kein Punkt', height: 72),
      const SizedBox(height: 4),
      _text(w == null ? 'Das waren die Aufträge:' : 'Und das waren alle Aufträge:'),
      const SizedBox(height: 14),
      _panel([
        for (final p in w == null ? game.players : [w, ...game.players.where((p) => p != w)]) _orderRow(p),
      ]),
    ];
  }

  Widget _panel(List<Widget> rows) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    decoration: BoxDecoration(color: const Color(0x38000000), borderRadius: BorderRadius.circular(28)),
    child: Column(children: rows),
  );

  TextStyle get _rowStyle => pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: _fg);

  Widget _scoreRow(MissionPlayer p) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Head(p.look, size: 36),
        const SizedBox(width: 10),
        Expanded(child: Text(p.name, style: _rowStyle)),
        Text('${p.score} ${p.score == 1 ? 'Punkt' : 'Punkte'}', style: _rowStyle),
      ],
    ),
  );

  Widget _orderRow(MissionPlayer p) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Head(p.look, size: 44, mood: p == game.winner ? Mood.happy : Mood.smile),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(p.name, style: _rowStyle)),
                  Text('${p.score}', style: _rowStyle),
                ],
              ),
              Text(p.order, style: pantoText(fontSize: 16, color: _fg, height: 1.2)),
            ],
          ),
        ),
      ],
    ),
  );
}
