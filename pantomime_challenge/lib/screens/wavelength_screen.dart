import 'dart:math';

import 'package:flutter/material.dart';

import '../data/scales.dart';
import '../game/game.dart';
import '../game/game_mode.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../utils/sound_helper.dart';
import '../utils/vibration_helper.dart';
import 'map_screen.dart';

enum _Step { think, guess, reveal }

/// Wavelength: Eine Person denkt sich einen Begriff aus und legt fest, wo er
/// auf der Skala liegt. Ihr Team rät die Stelle.
class WavelengthScreen extends StatefulWidget {
  const WavelengthScreen({super.key, required this.game});

  final Game game;

  @override
  State<WavelengthScreen> createState() => _WavelengthScreenState();
}

class _WavelengthScreenState extends State<WavelengthScreen> {
  final _word = TextEditingController();
  late final List<(String, String)> _pile = [...scales]..shuffle();
  late (String, String) _scale = _nextScale();
  _Step _step = _Step.think;
  double _target = .5;
  double _guess = .5;

  Game get game => widget.game;

  (String, String) _nextScale() {
    if (_pile.isEmpty) _pile.addAll([...scales]..shuffle());
    return _pile.removeLast();
  }

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (await confirmLeave(context) && mounted) Navigator.pop(context);
  }

  void _handOver() {
    FocusScope.of(context).unfocus();
    setState(() {
      _guess = .5;
      _step = _Step.guess;
    });
  }

  void _reveal() {
    VibrationHelper.mediumImpact();
    final points = wavelengthPoints(_guess, _target);
    SoundHelper.play(
      points >= 9
          ? Sfx.goal
          : points > 0
          ? Sfx.right
          : Sfx.foul,
    );
    setState(() => _step = _Step.reveal);
  }

  void _next() {
    final team = game.team, from = team.score;
    game.commitTurn(points: wavelengthPoints(_guess, _target));
    Navigator.push(context, pantoRoute(MapScreen(game: game, moved: team, from: from)));
    if (game.finished) return;
    setState(() {
      _word.clear();
      _scale = _nextScale();
      _target = _guess = .5;
      _step = _Step.think;
    });
  }

  @override
  Widget build(BuildContext context) {
    final points = wavelengthPoints(_guess, _target);
    final (title, hint) = switch (_step) {
      _Step.think => (game.team.name, 'Eine Person denkt sich einen Begriff aus und zeigt, wo er liegt.'),
      _Step.guess => (_word.text.trim(), 'Handy an das Team. Wo liegt der Begriff?'),
      _Step.reveal => (
        points == 0
            ? 'Kein Feld'
            : points == 1
            ? '1 Feld vor'
            : '$points Felder vor',
        points == 10
            ? 'Volltreffer!'
            : points >= 6
            ? 'Ganz schön nah dran.'
            : 'Das ging daneben.',
      ),
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        body: Stage(
          color: GameMode.wavelength.color,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          RoundIcon(Icons.pause_rounded, label: 'Pause', color: PantoColors.ink, onPressed: _leave),
                          Expanded(
                            child: Text(
                              'Runde ${game.round}',
                              textAlign: TextAlign.center,
                              style: pantoText(fontSize: 18, fontWeight: FontWeight.w700, color: PantoColors.ink),
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) => SingleChildScrollView(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minHeight: box.maxHeight),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: 96,
                                    width: double.infinity,
                                    child: Center(child: BigWord(title, max: 52, color: PantoColors.ink)),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    hint,
                                    textAlign: TextAlign.center,
                                    style: pantoText(fontSize: 18, color: PantoColors.ink),
                                  ),
                                  const SizedBox(height: 24),
                                  _Dial(
                                    value: _step == _Step.think ? _target : _guess,
                                    target: _step == _Step.reveal ? _target : null,
                                    onChanged: _step == _Step.reveal
                                        ? null
                                        : (v) => setState(() => _step == _Step.think ? _target = v : _guess = v),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(child: _pole(_scale.$1, TextAlign.left)),
                                      const SizedBox(width: 16),
                                      Expanded(child: _pole(_scale.$2, TextAlign.right)),
                                    ],
                                  ),
                                  if (_step == _Step.think) ...[
                                    const SizedBox(height: 22),
                                    TextField(
                                      controller: _word,
                                      maxLength: 30,
                                      textCapitalization: TextCapitalization.sentences,
                                      onChanged: (_) => setState(() {}),
                                      style: pantoText(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: PantoColors.ink,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Dein Begriff',
                                        hintStyle: pantoText(fontSize: 20, color: PantoColors.muted),
                                        counterText: '',
                                        filled: true,
                                        fillColor: Colors.white,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(20),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      switch (_step) {
                        _Step.think => PillButton(
                          label: 'Verdecken',
                          height: 72,
                          onPressed: _word.text.trim().isEmpty ? null : _handOver,
                        ),
                        _Step.guess => PillButton(label: 'Auflösen', height: 72, onPressed: _reveal),
                        _Step.reveal => PillButton(label: 'Zur Karte', height: 72, onPressed: _next),
                      },
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pole(String text, TextAlign align) => Text(
    text,
    textAlign: align,
    style: pantoText(fontSize: 22, fontWeight: FontWeight.w700, color: PantoColors.ink),
  );
}

/// Halbkreis-Skala mit Zeiger, per Finger oder Bedienhilfe verstellbar.
class _Dial extends StatelessWidget {
  const _Dial({required this.value, required this.target, required this.onChanged});

  final double value;
  final double? target;
  final ValueChanged<double>? onChanged;

  void _move(Offset p, Size size) {
    final c = Offset(size.width / 2, size.height - _DialPainter.hub);
    final a = atan2(c.dy - p.dy, p.dx - c.dx); // 0 rechts, pi links
    final v = p.dy > c.dy ? (p.dx < c.dx ? 0.0 : 1.0) : 1 - a / pi;
    onChanged!(v.clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = min(box.maxWidth, 420.0);
      final size = Size(w, w / 2 + _DialPainter.hub);
      final move = onChanged == null ? null : (Offset p) => _move(p, size);
      return Semantics(
        slider: true,
        label: 'Position auf der Skala',
        value: '${(value * 100).round()} Prozent',
        increasedValue: '${((value + .1).clamp(0, 1) * 100).round()} Prozent',
        decreasedValue: '${((value - .1).clamp(0, 1) * 100).round()} Prozent',
        onIncrease: onChanged == null ? null : () => onChanged!((value + .1).clamp(0, 1)),
        onDecrease: onChanged == null ? null : () => onChanged!((value - .1).clamp(0, 1)),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: move == null ? null : (d) => move(d.localPosition),
          onHorizontalDragStart: move == null ? null : (d) => move(d.localPosition),
          onHorizontalDragUpdate: move == null ? null : (d) => move(d.localPosition),
          onVerticalDragStart: move == null ? null : (d) => move(d.localPosition),
          onVerticalDragUpdate: move == null ? null : (d) => move(d.localPosition),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: target == null ? 0 : 1),
            duration: Duration(milliseconds: target == null || MediaQuery.disableAnimationsOf(context) ? 0 : 500),
            curve: Curves.easeOutBack,
            builder: (_, t, __) => CustomPaint(size: size, painter: _DialPainter(value, target, t)),
          ),
        ),
      );
    },
  );
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.value, this.target, this.reveal);

  static const hub = 26.0;

  final double value;
  final double? target;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height - hub);
    final r = size.width / 2;
    final face = Rect.fromCircle(center: c, radius: r);
    canvas.drawArc(face.shift(const Offset(0, 8)), pi, pi, true, Paint()..color = const Color(0x33000000));
    canvas.drawArc(face, pi, pi, true, Paint()..color = Colors.white);
    final t = target;
    if (t != null) {
      // innen 10 Punkte, außen mindestens 8
      for (final (half, color) in [(.25, const Color(0xFFFFC3AC)), (.05, PantoColors.orange)]) {
        final from = max(0.0, t - half * reveal), to = min(1.0, t + half * reveal);
        canvas.drawArc(face.deflate(10), pi + pi * from, pi * (to - from), true, Paint()..color = color);
      }
    }
    for (var i = 1; i < 10; i++) {
      final d = Offset(cos(pi + pi * i / 10), sin(pi + pi * i / 10));
      canvas.drawLine(
        c + d * (r - 12),
        c + d * (r - (i == 5 ? 34 : 24)),
        Paint()
          ..color = const Color(0xFFD9D0CB)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
    final a = pi + pi * value;
    final dir = Offset(cos(a), sin(a)), side = Offset(-dir.dy, dir.dx);
    final tip = c + dir * (r - 44);
    canvas.drawPath(
      Path()
        ..moveTo((c + side * 11).dx, (c + side * 11).dy)
        ..lineTo((tip + side * 3).dx, (tip + side * 3).dy)
        ..lineTo((tip - side * 3).dx, (tip - side * 3).dy)
        ..lineTo((c - side * 11).dx, (c - side * 11).dy)
        ..close(),
      Paint()
        ..color = PantoColors.ink
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(tip, 3, Paint()..color = PantoColors.ink);
    canvas.drawCircle(c, 22, Paint()..color = PantoColors.ink);
    canvas.drawCircle(c, 8, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.value != value || old.target != target || old.reveal != reveal;
}
