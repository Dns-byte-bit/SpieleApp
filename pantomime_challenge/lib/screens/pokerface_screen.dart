import 'package:flutter/material.dart';

import '../game/game_mode.dart';
import '../game/pokerface_game.dart';
import '../services/game_recorder.dart';
import '../ui/head.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../utils/sound_helper.dart';
import '../utils/vibration_helper.dart';

enum _Step { turn, reveal, who, result, end }

/// Pokerface: heimlich schauen, laut mehr sagen, weitergeben, bis jemand
/// „Panto!“ ruft.
class PokerfaceScreen extends StatefulWidget {
  const PokerfaceScreen({super.key, required this.game});

  final PokerfaceGame game;

  @override
  State<PokerfaceScreen> createState() => _PokerfaceScreenState();
}

class _PokerfaceScreenState extends State<PokerfaceScreen> {
  _Step _step = _Step.turn;

  /// Karte aufgedeckt, und ob sie es schon einmal war.
  bool _open = false, _seen = false;

  /// Wem gerade nicht geglaubt wird, und seine echte Zahl.
  late PokerPlayer _doubted;
  late int _number;

  late PokerPlayer _loser;

  PokerfaceGame get game => widget.game;
  static const _fg = Colors.white;

  bool get _small => MediaQuery.sizeOf(context).height < 700;

  Future<void> _leave() async {
    if (await confirmLeave(context) && mounted) Navigator.pop(context);
  }

  void _flip() {
    VibrationHelper.lightImpact();
    setState(() {
      _open = !_open;
      _seen = true;
    });
  }

  void _pass() => setState(() {
    game.pass();
    _open = _seen = false;
  });

  void _doubt(PokerPlayer p, int number) {
    SoundHelper.play(Sfx.right);
    VibrationHelper.mediumImpact();
    setState(() {
      _doubted = p;
      _number = number;
      _step = _Step.reveal;
    });
  }

  void _truth() {
    final others = _others;
    if (others.length == 1) return _lose(others.single);
    setState(() => _step = _Step.who);
  }

  void _lose(PokerPlayer p) {
    SoundHelper.play(Sfx.foul);
    VibrationHelper.mediumImpact();
    setState(() {
      game.loseHeart(p);
      _loser = p;
      _step = _Step.result;
    });
  }

  void _next() => setState(() {
    game.nextRound(_loser);
    _open = _seen = false;
    _step = _Step.turn;
  });

  void _finish() {
    recordPokerface(game);
    SoundHelper.play(Sfx.win);
    setState(() => _step = _Step.end);
  }

  void _again() => Navigator.pushReplacement(context, pantoRoute(PokerfaceScreen(game: game.again())));

  List<PokerPlayer> get _others => [
    for (final p in game.active)
      if (p != _doubted) p,
  ];

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == _Step.end,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      body: Stage(
        color: GameMode.pokerface.color,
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
                          key: ValueKey((_step, game.current)),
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
      if (_step == _Step.turn)
        RoundIcon(
          Icons.refresh_rounded,
          label: 'Neue Zahl',
          onPressed: () => setState(() {
            game.draw();
            _open = _seen = false;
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

  /// Solange der Nächste nicht geschaut hat, kann man den Letzten noch
  /// anzweifeln, danach nur noch ihn selbst.
  List<Widget> _buttons() => switch (_step) {
    _Step.turn when _seen => [
      _button('Weitergeben', _pass),
      const SizedBox(height: 10),
      _quiet('PANTO! ${game.current.name} lügt', () => _doubt(game.current, game.number)),
    ],
    _Step.turn => [
      _button('Weitergeben', null),
      const SizedBox(height: 10),
      if (game.previous case final p?)
        _quiet('PANTO! ${p.player.name} lügt', () => _doubt(p.player, p.number))
      else
        const SizedBox(height: 60),
    ],
    _Step.reveal => [
      _button('Ja, gelogen', () => _lose(_doubted)),
      const SizedBox(height: 10),
      _quiet('Nein, alles wahr', _truth),
    ],
    _Step.who => const [],
    _Step.result when game.finished => [_button('Zum Sieger', _finish)],
    _Step.result => [_button('Weiter', _next)],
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

  Widget _head(PokerPlayer p, {double? size, Mood mood = Mood.smile, bool masked = false}) => Toy(
    child: Head(p.look, size: size ?? (_small ? 104 : 150), mood: mood, masked: masked),
  );

  List<Widget> _body() => switch (_step) {
    _Step.turn => _turn(),
    _Step.reveal => [
      _head(_doubted, masked: true),
      const SizedBox(height: 10),
      _text('Die Zahl von ${_doubted.name}:'),
      _title('$_number', height: _small ? 110 : 170, max: _small ? 110 : 170),
      const SizedBox(height: 4),
      _text('Hat ${_doubted.name} mehr gesagt?'),
    ],
    _Step.who => [
      _title('Wer hat gerufen?', height: 72),
      const SizedBox(height: 4),
      _text('${_doubted.name} war ehrlich. Das kostet ein Herz.'),
      const SizedBox(height: 18),
      HeadGrid(people: [for (final p in _others) (p.name, p.look)], color: _fg, onTap: (i) => _lose(_others[i])),
    ],
    _Step.result => [
      _head(_loser, size: _small ? 88 : 140, mood: Mood.shock),
      const SizedBox(height: 6),
      _title(_loser.out ? '${_loser.name} ist raus' : '${_loser.name} verliert ein Herz', height: _small ? 84 : 110),
      const SizedBox(height: 14),
      _hearts(game.players),
    ],
    _Step.end => [
      _head(game.active.single, mood: Mood.happy, size: _small ? 130 : 180),
      const SizedBox(height: 10),
      _title('${game.active.single.name} gewinnt'),
      const SizedBox(height: 16),
      _hearts(game.ranking),
    ],
  };

  /// Die Karte sieht bei jeder Zahl gleich aus, nur die Zahl ändert sich.
  List<Widget> _turn() {
    final p = game.current;
    final head = _small ? 92.0 : 170.0, peek = head * .74;
    return [
      _title(p.name, height: _small ? 60 : 72),
      _HeartRow(p.hearts, size: 24),
      SizedBox(height: _small ? 4 : 8),
      _text(
        !_seen
            ? 'Nur du darfst schauen.'
            : game.previous == null
            ? 'Sag laut eine Zahl. Lügen ist erlaubt.'
            : 'Sag laut mehr als ${game.previous!.player.name}. Lügen ist erlaubt.',
      ),
      SizedBox(height: _small ? 2 : 8),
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
        hint: _open ? 'Zudecken' : null,
        child: Material(
          color: PantoColors.paper,
          borderRadius: BorderRadius.circular(32),
          child: InkWell(
            borderRadius: BorderRadius.circular(32),
            onTap: _flip,
            child: SizedBox(
              height: _small ? 112 : 210,
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Center(
                  child: _open
                      ? BigWord('${game.number}', max: _small ? 84 : 160)
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.touch_app_rounded, size: 44, color: PantoColors.ink),
                            const SizedBox(height: 8),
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
      ),
    ];
  }

  Widget _hearts(List<PokerPlayer> players) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    decoration: BoxDecoration(color: const Color(0x38000000), borderRadius: BorderRadius.circular(28)),
    child: Column(
      children: [
        for (final p in players)
          Opacity(
            opacity: p.out ? .5 : 1,
            child: Padding(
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
                  _HeartRow(p.hearts, size: 22),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _HeartRow extends StatelessWidget {
  const _HeartRow(this.count, {required this.size});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: count == 1 ? '1 Herz' : '$count Herzen',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < PokerfaceGame.startHearts; i++)
          Icon(
            Icons.favorite_rounded,
            size: size,
            color: i < count ? const Color(0xFFFF5B73) : const Color(0x40FFFFFF),
          ),
      ],
    ),
  );
}
