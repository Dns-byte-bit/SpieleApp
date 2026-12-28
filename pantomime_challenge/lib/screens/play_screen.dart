import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/deck.dart';
import '../game/game.dart';
import '../game/game_mode.dart';
import '../ui/drawing_pad.dart';
import '../ui/figure.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../utils/sound_helper.dart';
import '../utils/vibration_helper.dart';
import 'map_screen.dart';

enum _Phase { ready, turn, review }

/// Ein Spiel von „Bereit?“ bis zur letzten Auswertung.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.game});

  final Game game;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _clock =
      AnimationController(
          vsync: this,
          duration: Duration(seconds: game.settings.seconds),
          animationBehavior: AnimationBehavior.preserve, // Spielzeit, keine Zierde
        )
        ..addListener(_tick)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) _timeUp();
        });

  _Phase _phase = _Phase.ready;
  bool _paused = false;
  int _lastSecond = -1;

  /// Kurzer Schriftzug über dem Spiel; blockiert keine Eingabe.
  ({String text, String slot, int id})? _flash;
  int _flashId = 0;
  Timer? _flashTimer;

  Game get game => widget.game;
  GameMode get mode => game.settings.mode;

  /// Im Mix wechselt mit jedem Begriff die ganze Farbwelt.
  GameMode get _world => _phase == _Phase.turn ? game.current?.mode ?? mode : mode;
  Color get _bg => _world.color;
  Color get _fg => _world.on;
  int get _secondsLeft => (game.settings.seconds * (1 - _clock.value)).ceil();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flashTimer?.cancel();
    _clock.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _phase == _Phase.turn && !_paused) _pause();
  }

  void _tick() {
    final s = _secondsLeft;
    if (s == _lastSecond) return;
    _lastSecond = s;
    if (_phase == _Phase.turn && s > 0 && s <= 5) {
      SoundHelper.play(Sfx.tick);
      VibrationHelper.selectionClick();
    }
  }

  void _show(String text, String slot, int millis) {
    _flashTimer?.cancel();
    setState(() => _flash = (text: text, slot: slot, id: _flashId++));
    _flashTimer = Timer(Duration(milliseconds: millis), () {
      if (mounted) setState(() => _flash = null);
    });
  }

  void _begin() {
    game.startTurn();
    _lastSecond = -1;
    setState(() => _phase = _Phase.turn);
    _clock.forward(from: 0);
    SoundHelper.play(Sfx.start);
    _show('Los!', 'start', 700);
  }

  void _mark(WordCard card, Mark mark) {
    if (_phase != _Phase.turn || _paused || !game.mark(card, mark)) return;
    switch (mark) {
      case Mark.right:
        VibrationHelper.mediumImpact();
        SoundHelper.play(Sfx.right);
        _show('+1', 'right', 650);
      case Mark.foul:
        VibrationHelper.heavyImpact();
        SoundHelper.play(Sfx.foul);
        _show('−1', 'taboo', 650);
      case Mark.skipped:
        SoundHelper.play(Sfx.skip);
        setState(() {});
    }
  }

  void _timeUp() {
    if (_phase != _Phase.turn) return;
    game.endTurn();
    SoundHelper.play(Sfx.timeup);
    VibrationHelper.heavyImpact();
    setState(() => _phase = _Phase.review);
    _show('Zeit!', 'timeup', 900);
  }

  Future<void> _pause() async {
    if (_paused) return;
    _paused = true;
    _clock.stop();
    final leave = await confirmLeave(context);
    if (!mounted) return;
    _paused = false;
    if (leave) {
      Navigator.pop(context);
    } else if (_phase == _Phase.turn) {
      _clock.forward();
    }
  }

  void _commit() {
    final team = game.team, from = team.score;
    game.commitTurn();
    Navigator.push(context, pantoRoute(MapScreen(game: game, moved: team, from: from)));
    if (game.finished) return;
    _clock.reset();
    setState(() => _phase = _Phase.ready);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _pause();
    },
    child: Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _world.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Stage(color: _bg, child: const SizedBox.expand()),
            if (_phase == _Phase.turn) _drain(),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: KeyedSubtree(
                      key: ValueKey((_phase, game.round, game.team.name)),
                      child: switch (_phase) {
                        _Phase.ready => _ready(),
                        _Phase.turn => _turn(),
                        _Phase.review => _review(),
                      },
                    ),
                  ),
                ),
              ),
            ),
            if (_flash case final f?)
              IgnorePointer(
                child: _FlashView(key: ValueKey(f.id), text: f.text, slot: f.slot),
              ),
          ],
        ),
      ),
    ),
  );

  /// Die Fläche läuft mit der Zeit leer: der Timer ist der ganze Bildschirm.
  Widget _drain() => AnimatedBuilder(
    animation: _clock,
    builder: (_, __) => Align(
      alignment: Alignment.topCenter,
      child: FractionallySizedBox(
        heightFactor: _clock.value.clamp(0, 1),
        widthFactor: 1,
        child: const ColoredBox(color: Color(0x33000000)),
      ),
    ),
  );

  Widget _header({required Widget center, Widget trailing = const SizedBox(width: 48)}) => Row(
    children: [
      RoundIcon(Icons.pause_rounded, label: 'Pause', color: _fg, onPressed: _pause),
      Expanded(child: Center(child: center)),
      trailing,
    ],
  );

  // ------------------------------------------------------------- Bereit

  Widget _ready() {
    final first = game.round == 1 && game.team == game.teams.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        children: [
          _header(
            center: Text(
              game.lastRound ? 'Letzte Runde' : 'Runde ${game.round}',
              style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: _fg),
            ),
            trailing: RoundIcon(
              Icons.map_rounded,
              label: 'Karte',
              color: _fg,
              onPressed: () => Navigator.push(context, pantoRoute(MapScreen(game: game))),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: LayoutBuilder(
                    builder: (_, box) {
                      final size = box.biggest.shortestSide.clamp(0.0, 360.0);
                      final emblem = Toy(child: Prop(mode.name, size: size));
                      return first
                          ? emblem
                          : SizedBox.square(
                              dimension: size,
                              child: Figure('switch', fallback: emblem),
                            );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 118,
                  width: double.infinity,
                  child: Center(child: BigWord(game.team.name, max: 56, color: _fg)),
                ),
                const SizedBox(height: 10),
                Text(
                  'Eine Person nimmt das Handy.\n${mode.tagline}',
                  textAlign: TextAlign.center,
                  style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: _fg),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PillButton(label: 'Bereit', height: 76, fontSize: 25, onPressed: _begin),
        ],
      ),
    );
  }

  // ------------------------------------------------------------- Zug

  Widget _turn() {
    final card = game.current;
    if (card == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 2),
              _timer(),
              Expanded(
                child: Text(
                  game.team.name,
                  maxLines: 1,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: _fg),
                ),
              ),
              RoundIcon(Icons.pause_rounded, label: 'Pause', color: _fg, onPressed: _pause),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, a) {
                if (MediaQuery.disableAnimationsOf(context)) return FadeTransition(opacity: a, child: child);
                final incoming = child.key == ValueKey(card);
                return SlideTransition(
                  position: Tween(begin: Offset(incoming ? .5 : -1.2, 0), end: Offset.zero).animate(a),
                  child: FadeTransition(
                    // easeOutBack schwingt über 1 hinaus, Deckkraft darf das nicht.
                    opacity: a.drive(Animatable<double>.fromCallback((v) => (v / .6).clamp(0.0, 1.0))),
                    child: child,
                  ),
                );
              },
              child: _CardView(key: ValueKey(card), card: card, showMode: mode == GameMode.mix),
            ),
          ),
          if (card.mode == GameMode.taboo) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => _mark(card, Mark.foul),
              style: TextButton.styleFrom(minimumSize: const Size(0, 48), foregroundColor: _fg),
              icon: const Icon(Icons.block_rounded),
              label: Text(
                'Verbotenes Wort gesagt',
                style: pantoText(fontWeight: FontWeight.w700, color: _fg),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: PillButton.quiet(
                  label: 'Überspringen',
                  on: _fg,
                  height: 88,
                  onPressed: () => _mark(card, Mark.skipped),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 5,
                child: PillButton(label: 'Richtig', height: 88, fontSize: 27, onPressed: () => _mark(card, Mark.right)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timer() => AnimatedBuilder(
    animation: _clock,
    builder: (context, _) {
      final s = _secondsLeft;
      final urgent = s <= 10;
      final beat = urgent && !MediaQuery.disableAnimationsOf(context)
          ? 1 + .12 * (1 - ((game.settings.seconds * _clock.value) % 1))
          : 1.0;
      return Semantics(
        label: 'Noch $s Sekunden',
        excludeSemantics: true,
        child: Transform.scale(
          scale: beat,
          alignment: Alignment.centerLeft,
          child: Text(
            '$s',
            textScaler: TextScaler.noScaling,
            style: pantoText(
              fontSize: 58,
              fontWeight: FontWeight.w900,
              height: 1,
              color: _fg,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
      );
    },
  );

  // ------------------------------------------------------------- Auswertung

  Widget _review() {
    final p = game.turnPoints;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        children: [
          _header(
            center: Text(
              game.team.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: _fg),
            ),
          ),
          const SizedBox(height: 8),
          Text(switch (p) {
            0 => 'Kein Feld',
            1 => '1 Feld vor',
            -1 => '1 Feld zurück',
            < 0 => '${-p} Felder zurück',
            _ => '$p Felder vor',
          }, style: pantoText(fontSize: 48, fontWeight: FontWeight.w900, height: 1.1, color: _fg)),
          Text(
            'Falsch gezählt? Tippt das Wort an.',
            style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: _fg),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Material(
                color: PantoColors.paper,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: game.turn.length,
                  itemBuilder: (_, i) => _reviewRow(game.turn[i]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          PillButton(label: 'Zur Karte', onPressed: _commit),
        ],
      ),
    );
  }

  Widget _reviewRow(TurnEntry e) {
    final (icon, color) = switch (e.mark) {
      Mark.right => (Icons.check_circle_rounded, const Color(0xFF0E8A63)),
      Mark.skipped => (Icons.remove_circle_outline_rounded, PantoColors.muted),
      Mark.foul => (Icons.block_rounded, PantoColors.red),
    };
    return Semantics(
      button: true,
      label: '${e.card.term}, ${e.mark == Mark.right ? 'richtig' : 'nicht erraten'}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => setState(() => game.toggle(e)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  e.card.term,
                  style: pantoText(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: e.mark == Mark.right ? PantoColors.ink : PantoColors.muted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(icon, color: color, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}

/// Die Karte mit dem Begriff. Beim Zeichnen wird sie zur Zeichenfläche.
class _CardView extends StatefulWidget {
  const _CardView({super.key, required this.card, required this.showMode});

  final WordCard card;
  final bool showMode;

  @override
  State<_CardView> createState() => _CardViewState();
}

class _CardViewState extends State<_CardView> {
  bool _drawing = false;

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final fg = card.mode.on;
    if (_drawing) return const DrawingPad();
    final extras = card.forbidden.isNotEmpty || card.challenge != null;
    return LayoutBuilder(
      builder: (context, box) {
        // Auf kleinen Displays gehört der Platz dem Begriff.
        final roomy = box.maxHeight > (extras ? 430 : 270);
        return Column(
          children: [
            if (roomy)
              Flexible(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: LayoutBuilder(
                    builder: (_, b) => Toy(child: Prop(card.mode.name, size: b.biggest.shortestSide.clamp(0, 320))),
                  ),
                ),
              ),
            if (widget.showMode)
              Text(
                card.mode.label,
                style: pantoText(fontSize: 21, fontWeight: FontWeight.w700, color: fg),
              ),
            Expanded(
              flex: 4,
              child: Center(child: BigWord(card.term, max: 76, color: fg)),
            ),
            if (card.forbidden.isNotEmpty)
              _panel(
                Column(
                  children: [
                    for (final w in card.forbidden)
                      Text(
                        w,
                        style: pantoText(fontSize: 21, fontWeight: FontWeight.w700, color: fg, height: 1.36),
                      ),
                  ],
                ),
              ),
            if (card.challenge != null)
              _panel(
                Text(
                  card.challenge!,
                  textAlign: TextAlign.center,
                  style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: fg),
                ),
              ),
            if (card.mode == GameMode.draw)
              PillButton.quiet(
                label: 'Verdecken und zeichnen',
                on: fg,
                height: 60,
                onPressed: () => setState(() => _drawing = true),
              ),
          ],
        );
      },
    );
  }

  Widget _panel(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    decoration: BoxDecoration(color: const Color(0x33000000), borderRadius: BorderRadius.circular(28)),
    child: child,
  );
}

/// „Los!“, „+1“, „Zeit!“: federt auf und verschwindet.
class _FlashView extends StatelessWidget {
  const _FlashView({super.key, required this.text, required this.slot});

  final String text;
  final String slot;

  bool get _overObject => slot == 'right' || slot == 'taboo';

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0, 1),
        child: Transform.scale(scale: .6 + .4 * v, child: child),
      ),
      child: Align(
        // „Richtig“ und „Verboten“ liegen über dem Objekt, damit der nächste
        // Begriff sofort lesbar ist.
        alignment: _overObject ? const Alignment(0, -.62) : Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (Figures.has(slot) || slot == 'right' || slot == 'timeup') Prop(slot, size: _overObject ? 170 : 230),
            if (slot != 'right')
              Text(
                text,
                textScaler: TextScaler.noScaling,
                style: pantoText(fontSize: 92, fontWeight: FontWeight.w900, color: Colors.white).copyWith(
                  shadows: const [Shadow(color: Color(0x66000000), offset: Offset(0, 6), blurRadius: 22)],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
