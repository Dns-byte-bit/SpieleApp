import 'package:flutter/material.dart';

import '../game/bluff_game.dart';
import '../game/game_mode.dart';
import '../services/game_recorder.dart';
import '../ui/head.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../utils/sound_helper.dart';
import '../utils/vibration_helper.dart';

enum _Step { deal, play, vote, guess, result, end }

/// Bluff: Das Handy geht einmal herum, danach liegt es weg, bis alle auf eine
/// Person gezeigt haben.
class BluffScreen extends StatefulWidget {
  const BluffScreen({super.key, required this.game});

  final BluffGame game;

  @override
  State<BluffScreen> createState() => _BluffScreenState();
}

class _BluffScreenState extends State<BluffScreen> {
  _Step _step = _Step.deal;

  /// Wer das Handy gerade hat.
  int _at = 0;

  /// Karte aufgedeckt, und ob sie es schon einmal war.
  bool _open = false, _seen = false;

  /// Nach der Abstimmung: erwischt? Danach: Wort erraten?
  bool _caught = false, _wordShown = false, _guessed = false;

  BluffGame get game => widget.game;
  static const _fg = Colors.white;

  bool get _small => MediaQuery.sizeOf(context).height < 700;

  Future<void> _leave() async {
    if (await confirmLeave(context) && mounted) Navigator.pop(context);
  }

  void _dealAgain() {
    _step = _Step.deal;
    _at = 0;
    _open = _seen = _caught = _wordShown = _guessed = false;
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
    if (++_at == game.players.length) _step = _Step.play;
  });

  void _vote(BluffPlayer? p) {
    _caught = p == game.bluffer;
    SoundHelper.play(_caught ? Sfx.right : Sfx.foul);
    VibrationHelper.mediumImpact();
    setState(() {
      if (_caught) {
        _step = _Step.guess;
      } else {
        game.score(caught: false);
        _step = _Step.result;
      }
    });
  }

  void _judge(bool guessed) {
    game.score(caught: true, guessed: guessed);
    SoundHelper.play(guessed ? Sfx.foul : Sfx.goal);
    setState(() {
      _guessed = guessed;
      _step = _Step.result;
    });
  }

  void _finish() {
    recordBluff(game);
    SoundHelper.play(Sfx.win);
    setState(() => _step = _Step.end);
  }

  void _again() => Navigator.pushReplacement(context, pantoRoute(BluffScreen(game: game.again())));

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == _Step.end,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      body: Stage(
        color: GameMode.bluff.color,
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
      if (_step == _Step.deal || _step == _Step.play)
        RoundIcon(
          Icons.refresh_rounded,
          label: 'Neues Wort',
          onPressed: () => setState(() {
            game.redeal();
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
    _Step.play => [_button('Alle waren dran', () => setState(() => _step = _Step.vote))],
    _Step.vote => const [],
    _Step.guess when !_wordShown => [_button('Wort zeigen', () => setState(() => _wordShown = true))],
    _Step.guess => [
      _button('Falsch geraten', () => _judge(false)),
      const SizedBox(height: 10),
      _quiet('Richtig geraten', () => _judge(true)),
    ],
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

  List<Widget> _body() => switch (_step) {
    _Step.deal => _deal(),
    _Step.play => [
      _head(game.starter),
      const SizedBox(height: 10),
      _title('${game.starter.name} fängt\u00a0an', height: 104),
      const SizedBox(height: 10),
      _text('Jeder macht ${game.kind.label}, reihum und jeder etwas anderes. ${game.kind.rule}'),
      const SizedBox(height: 14),
      _text('Legt das Handy weg.'),
    ],
    _Step.vote => [
      _title('3, 2, 1!', height: 64),
      const SizedBox(height: 4),
      _text('Alle zeigen gleichzeitig auf eine Person. Auf wen zeigen die meisten?'),
      const SizedBox(height: 18),
      HeadGrid(
        people: [for (final p in game.players) (p.name, p.look)],
        color: _fg,
        onTap: (i) => _vote(game.players[i]),
      ),
      const SizedBox(height: 14),
      _quiet('Unentschieden', () => _vote(null)),
    ],
    _Step.guess => [
      _head(game.bluffer, mood: Mood.shock, masked: true),
      const SizedBox(height: 10),
      _title(_wordShown ? game.word : 'Erwischt!'),
      const SizedBox(height: 8),
      _text(
        _wordShown
            ? 'Hat ${game.bluffer.name} das Wort erraten?'
            : '${game.bluffer.name} hat geblufft und darf jetzt einmal raten: Welches Wort war es?',
      ),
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
      _Scores(game),
    ],
  };

  Widget _head(BluffPlayer p, {double? size, Mood mood = Mood.smile, bool masked = false}) => Toy(
    child: Head(p.look, size: size ?? (_small ? 104 : 150), mood: mood, masked: masked),
  );

  List<BluffPlayer> get _first {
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

  /// Karte zum Anschauen. Der Bluffer sieht dieselbe Karte, damit niemand an
  /// Farbe oder Helligkeit etwas merkt.
  List<Widget> _deal() {
    final p = game.players[_at], bluffs = p == game.bluffer;
    final head = _small ? 92.0 : 170.0, peek = head * .74;
    return [
      _title(p.name, height: 72),
      const SizedBox(height: 4),
      _text(_open ? 'Merk es dir und gib weiter.' : 'Nur du darfst schauen.'),
      SizedBox(height: _small ? 2 : 8),
      // Schaut über den Kartenrand, bei allen gleich.
      SizedBox(
        height: peek,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: head,
          child: Head(p.look, size: head, disc: false),
        ),
      ),
      Semantics(
        button: true,
        label: _open ? 'Karte zudecken' : 'Karte aufdecken',
        child: Material(
          color: PantoColors.paper,
          borderRadius: BorderRadius.circular(32),
          child: InkWell(
            borderRadius: BorderRadius.circular(32),
            onTap: _flip,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                height: _small ? 156 : 200,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _open
                      ? [
                          Expanded(child: Center(child: BigWord(bluffs ? 'Du bluffst!' : game.word, max: 48))),
                          Text(
                            bluffs
                                ? 'Du kennst das Wort nicht. Mach trotzdem ${game.kind.label} und lass dir nichts anmerken.'
                                : 'Mach ${game.kind.label} dazu. Aber verrate nicht zu viel: Einer kennt das Wort nicht.',
                            textAlign: TextAlign.center,
                            style: pantoText(fontSize: 17, color: PantoColors.muted, height: 1.25),
                          ),
                        ]
                      : [
                          const Icon(Icons.touch_app_rounded, size: 56, color: PantoColors.ink),
                          const SizedBox(height: 10),
                          Text(
                            _seen ? 'Nochmal anschauen' : 'Antippen zum Anschauen',
                            textAlign: TextAlign.center,
                            style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
                          ),
                        ],
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _result() {
    final b = game.bluffer.name;
    final (title, text) = !_caught
        ? ('Reingelegt!', '$b hat geblufft und bekommt 2 Punkte. Das Wort war „${game.word}“.')
        : _guessed
        ? ('Gerettet!', '$b hat das Wort erraten und bekommt 1 Punkt.')
        : ('Gut erkannt!', '$b ist aufgeflogen. Alle anderen bekommen 1 Punkt.');
    return [
      _head(game.bluffer, size: _small ? 88 : 140, mood: _caught && !_guessed ? Mood.shock : Mood.happy, masked: true),
      _title(title, height: _small ? 56 : 72),
      const SizedBox(height: 6),
      _text(text),
      const SizedBox(height: 20),
      _Scores(game),
    ];
  }
}

/// Punkte aller Spieler, schmal genug für zehn Leute.
class _Scores extends StatelessWidget {
  const _Scores(this.game);

  final BluffGame game;

  @override
  Widget build(BuildContext context) {
    final style = pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                  Expanded(child: Text(p.name, style: style)),
                  Text('${p.score} ${p.score == 1 ? 'Punkt' : 'Punkte'}', style: style),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
