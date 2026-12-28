import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/game.dart';
import '../game/map_path.dart';
import '../ui/figure.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../utils/sound_helper.dart';
import '../utils/vibration_helper.dart';
import 'result_screen.dart';

/// Die Dschungelkarte. Mit [moved] läuft dieses Team von [from] zu seinem
/// neuen Feld, ohne ist sie nur zum Nachschauen da.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.game, this.moved, this.from = 0});

  final Game game;
  final Team? moved;
  final int from;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with SingleTickerProviderStateMixin {
  static const _pawns = ['rot', 'blau', 'gruen', 'lila'];

  final _scroll = ScrollController();
  late final _walk = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 420 * (_to - _from).abs().clamp(1, 8)),
  );
  int _lastField = -1;
  double _mapHeight = 0;

  Game get game => widget.game;
  int get _goal => game.settings.fields;

  /// Das Ziel liegt immer am Tempel. Kurze Strecken starten weiter oben,
  /// der Weg davor wird abgeschnitten.
  int get _start => mapPath.length - 1 - _goal;
  double get _visible => min(1, mapPath[_start].dy + .112);
  Team get _focus => widget.moved ?? game.team;
  int get _from => min(widget.from, _goal);
  int get _to => game.field(_focus);

  /// Wo das laufende Team gerade ist, zwischen zwei Feldern mit Nachkomma.
  double get _position => widget.moved == null ? _to.toDouble() : _from + (_to - _from) * _walk.value;

  @override
  void initState() {
    super.initState();
    _lastField = _from;
    _walk.addListener(_step);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _follow();
      if (widget.moved == null || _from == _to) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _walk.value = 1;
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (mounted) _walk.forward();
    });
  }

  @override
  void dispose() {
    _walk.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _step() {
    _follow();
    final field = _position.round();
    if (field == _lastField) return;
    _lastField = field;
    VibrationHelper.selectionClick();
    SoundHelper.playHop(field);
    if (field == _to && _to == _goal) SoundHelper.play(Sfx.goal);
  }

  void _follow() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    _scroll.jumpTo((_at(_position).dy * _mapHeight - p.viewportDimension * .52).clamp(0, p.maxScrollExtent));
  }

  Offset _at(double field) {
    final spot = _start + field;
    final i = spot.floor().clamp(0, mapPath.length - 1), j = min(i + 1, mapPath.length - 1);
    return Offset.lerp(mapPath[i], mapPath[j], spot - i)!;
  }

  void _next() {
    if (widget.moved != null && game.finished) {
      Navigator.pushAndRemoveUntil(context, pantoRoute(ResultScreen(game: game)), (r) => r.isFirst);
    } else {
      Navigator.pop(context);
    }
  }

  String get _hint {
    final left = _goal - _to;
    if (left > 0) return left == 1 ? 'Noch 1 Feld bis zum Ziel' : 'Noch $left Felder bis zum Ziel';
    return game.finished || widget.moved == null ? 'Im Ziel!' : 'Im Ziel! Die anderen dürfen noch einmal.';
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: const Color(0xFF1C7A35),
      body: Stack(
        fit: StackFit.expand,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final width = min(box.maxWidth, 1100.0);
              _mapHeight = width / mapAspect;
              return SingleChildScrollView(
                controller: _scroll,
                physics: const ClampingScrollPhysics(),
                child: Center(
                  child: SizedBox(
                    width: width,
                    height: _mapHeight * _visible,
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.topCenter,
                        minHeight: _mapHeight,
                        maxHeight: _mapHeight,
                        child: AnimatedBuilder(
                          animation: _walk,
                          builder: (_, map) => Stack(
                            clipBehavior: Clip.none,
                            children: [map!, if (_start > 0) _edge(), ..._sprites(width)],
                          ),
                          child: Image.asset(
                            'assets/map/jungle.webp',
                            width: width,
                            height: _mapHeight,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.medium,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          _shade(Alignment.topCenter, 190),
          _shade(Alignment.bottomCenter, 170),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  child: Column(
                    children: [
                      IgnorePointer(
                        child: Column(
                          children: [
                            SizedBox(
                              height: 52,
                              width: double.infinity,
                              child: Center(child: BigWord(_focus.name, max: 40, color: Colors.white)),
                            ),
                            Text(
                              _hint,
                              textAlign: TextAlign.center,
                              style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      PillButton(
                        label: widget.moved == null
                            ? 'Zurück zum Spiel'
                            : game.finished
                            ? 'Zum Ergebnis'
                            : 'Weiter: ${game.team.name}',
                        onPressed: _next,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// Hinter dem Start wird der Dschungel dicht.
  Widget _edge() => Positioned(
    left: 0,
    right: 0,
    top: _mapHeight * (mapPath[_start].dy + .006),
    bottom: 0,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment(0, -1 + 2 * .024 / (1 - mapPath[_start].dy - .006)),
          colors: const [Color(0x001C7A35), Color(0xFF1C7A35)],
        ),
      ),
    ),
  );

  Widget _shade(Alignment side, double height) => IgnorePointer(
    child: Align(
      alignment: side,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: side, end: -side, colors: const [Color(0xCC0B3A18), Color(0x000B3A18)]),
        ),
      ),
    ),
  );

  /// Ziel und Figuren, von hinten nach vorn.
  List<Widget> _sprites(double width) {
    final spots = <(double, Offset, Widget)>[];
    final goal = mapPath.last;
    spots.add((goal.dy - .002, goal, _image('goal', null, width)));

    final byField = <int, List<Team>>{};
    for (final t in game.teams) {
      if (t != widget.moved) byField.putIfAbsent(game.field(t), () => []).add(t);
    }
    final moved = widget.moved;
    final resting = _walk.isDismissed || _walk.isCompleted || _from == _to;
    if (moved != null && resting) byField.putIfAbsent(_position.round(), () => []).add(moved);
    byField.forEach((field, teams) {
      for (var i = 0; i < teams.length; i++) {
        // Teams auf demselben Feld stehen nebeneinander.
        final at = mapPath[_start + field] + Offset((i - (teams.length - 1) / 2) * .062, i.isOdd ? .0035 : 0);
        spots.add((at.dy, at, _pawn(teams[i], width)));
      }
    });
    if (moved != null && !resting) {
      final hop = sin((_position % 1) * pi) * .02;
      final at = _at(_position);
      spots.add((at.dy, at - Offset(0, hop), _pawn(moved, width)));
    }
    spots.sort((a, b) => a.$1.compareTo(b.$1));

    final size = width * .3; // wie in tools/render_map.py
    return [
      for (final (_, at, child) in spots)
        Positioned(
          left: at.dx * width - size / 2,
          top: at.dy * _mapHeight - size * .78,
          width: size,
          height: size,
          child: IgnorePointer(child: child),
        ),
    ];
  }

  Widget _pawn(Team t, double width) => Semantics(
    label: '${t.name}, Feld ${game.field(t)} von $_goal',
    child: _image('pawn_${_pawns[t.colorIndex]}', _pawns[t.colorIndex], width),
  );

  /// Eigene Figur aus assets/figures, falls [slot] dort liegt.
  Widget _image(String name, String? slot, double width) {
    final image = Image.asset('assets/map/$name.webp', filterQuality: FilterQuality.medium, excludeFromSemantics: true);
    if (slot == null || !Figures.has(slot)) return image;
    return Align(
      alignment: const Alignment(0, .3),
      child: SizedBox.square(dimension: width * .2, child: Figure(slot)),
    );
  }
}
