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
import 'result_screen.dart';

enum _Step { ready, place, guess, reveal }

/// Wavelength: Eine Person tippt einen Begriff ein und stellt heimlich ein, wo er
/// auf der Skala liegt. Ihr Team sieht den Begriff und rät die Stelle.
/// Es gibt Punkte, keine Karte und keine Zeit.
class WavelengthScreen extends StatefulWidget {
  const WavelengthScreen({super.key, required this.game});

  final Game game;

  @override
  State<WavelengthScreen> createState() => _WavelengthScreenState();
}

class _WavelengthScreenState extends State<WavelengthScreen> {
  final List<(String, String, String)> _pile = [];
  late (String, String, String) _scale = _nextScale();
  final _word = TextEditingController();
  _Step _step = _Step.ready;

  /// Heimlich eingestellte Stelle. Leer, bis der Zeiger bewegt wurde.
  double? _placed;
  double _guess = .5;

  double get _target => _placed ?? .5;
  String get _term => _word.text.trim();

  Game get game => widget.game;

  (String, String, String) _nextScale() {
    if (_pile.isEmpty) _pile.addAll([...scales]..shuffle());
    return _pile.removeLast();
  }

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  void _otherScale() => setState(() {
    _scale = _nextScale();
    _word.clear();
    _placed = null;
  });

  void _cover() {
    FocusScope.of(context).unfocus();
    setState(() => _step = _Step.guess);
  }

  Future<void> _leave() async {
    if (await confirmLeave(context) && mounted) Navigator.pop(context);
  }

  void _reveal() {
    VibrationHelper.mediumImpact();
    SoundHelper.play(switch (wavelengthPoints(_guess, _target)) {
      3 => Sfx.goal,
      0 => Sfx.foul,
      _ => Sfx.right,
    });
    setState(() => _step = _Step.reveal);
  }

  void _next() {
    game.commitTurn(points: wavelengthPoints(_guess, _target));
    if (game.finished) {
      Navigator.pushReplacement(context, pantoRoute(ResultScreen(game: game)));
      return;
    }
    setState(() {
      _scale = _nextScale();
      _word.clear();
      _placed = null;
      _guess = .5;
      _step = _Step.ready;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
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
                            'Runde ${game.round} von ${game.settings.rounds}',
                            textAlign: TextAlign.center,
                            style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: PantoColors.ink),
                          ),
                        ),
                        if (_step == _Step.place)
                          RoundIcon(
                            Icons.refresh_rounded,
                            label: 'Andere Skala',
                            color: PantoColors.ink,
                            onPressed: _otherScale,
                          )
                        else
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
                              children: _step == _Step.ready ? _ready() : _play(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    switch (_step) {
                      _Step.ready => PillButton(
                        label: 'Bereit',
                        height: 76,
                        fontSize: 25,
                        onPressed: () => setState(() => _step = _Step.place),
                      ),
                      _Step.place => PillButton(
                        label: _term.isEmpty
                            ? 'Erst etwas eintippen'
                            : _placed == null
                            ? 'Jetzt den Zeiger einstellen'
                            : 'Verdecken',
                        height: 76,
                        fontSize: 25,
                        onPressed: _term.isEmpty || _placed == null ? null : _cover,
                      ),
                      _Step.guess => PillButton(label: 'Auflösen', height: 76, fontSize: 25, onPressed: _reveal),
                      _Step.reveal => PillButton(label: 'Weiter', height: 76, fontSize: 25, onPressed: _next),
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

  /// Auf kleinen Displays einzeilig, damit die ganze Skala zu sehen ist.
  Widget _title(String text, {bool oneLine = false}) => SizedBox(
    height: MediaQuery.sizeOf(context).height < 640 || oneLine ? 48 : 96,
    width: double.infinity,
    child: Center(child: BigWord(text, max: 52, color: PantoColors.ink)),
  );

  Widget _text(String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: PantoColors.ink),
  );

  /// Übergabe an das nächste Team, mit Punktestand.
  List<Widget> _ready() {
    final first = game.round == 1 && game.team == game.teams.first;
    return [
      if (first) ...[Toy(child: Prop(GameMode.wavelength.name, size: 170)), const SizedBox(height: 14)],
      _title(game.team.name),
      const SizedBox(height: 6),
      _text('Eine Person nimmt das Handy.\nNur sie darf auf die Skala schauen.'),
      if (!first) ...[
        const SizedBox(height: 28),
        ScoreList(game.ranking, highlight: game.teams, unit: ('Punkt', 'Punkte')),
      ],
    ];
  }

  List<Widget> _play() {
    final points = wavelengthPoints(_guess, _target);
    final (title, hint) = switch (_step) {
      _Step.guess => (_term, 'Handy an das Team. Wo liegt das? Stellt den Zeiger ein.'),
      _Step.reveal => switch (points) {
        3 => ('3 Punkte', '„$_term“: Volltreffer!'),
        2 => ('2 Punkte', '„$_term“: fast genau getroffen.'),
        1 => ('1 Punkt', '„$_term“: gerade noch dran.'),
        _ => ('Kein Punkt', '„$_term“: Das war zu weit weg.'),
      },
      _ => ('Denk dir was aus', 'Tipp es ein und zeig, wo es liegt.'),
    };
    return [
      _title(title, oneLine: _step == _Step.place),
      const SizedBox(height: 6),
      _text(hint),
      const SizedBox(height: 14),
      _Dial(
        value: _step == _Step.place ? _target : _guess,
        target: _step == _Step.reveal ? _target : null,
        onChanged: switch (_step) {
          _Step.place => (v) => setState(() => _placed = v),
          _Step.guess => (v) => setState(() => _guess = v),
          _ => null,
        },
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
      if (_step == _Step.place) ...[
        const SizedBox(height: 10),
        TextField(
          controller: _word,
          maxLength: 24,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
          decoration: InputDecoration(
            hintText: 'Zum Beispiel ${_scale.$3}',
            hintStyle: pantoText(fontSize: 20, color: PantoColors.muted),
            counterText: '',
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          ),
        ),
      ],
    ];
  }

  Widget _pole(String text, TextAlign align) => Text(
    text,
    textAlign: align,
    style: pantoText(fontSize: 22, fontWeight: FontWeight.w700, color: PantoColors.ink, height: 1.15),
  );
}

/// Halbkreis-Skala, per Finger oder Bedienhilfe verstellbar. Ohne [target]
/// bleibt die gesuchte Stelle geheim.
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
      const colors = {3: PantoColors.orange, 2: Color(0xFFFF9A76), 1: Color(0xFFFFD2C0)};
      for (final (points, reach) in wavelengthZones.reversed) {
        final from = max(0.0, t - reach * reveal), to = min(1.0, t + reach * reveal);
        canvas.drawArc(face.deflate(10), pi + pi * from, pi * (to - from), true, Paint()..color = colors[points]!);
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
    if (t != null && reveal > .9) {
      // Die Zahl steht in der Mitte ihres Streifens.
      var inner = 0.0;
      for (final (points, reach) in wavelengthZones) {
        final mid = points == 3 ? 0.0 : (inner + reach) / 2;
        for (final at in {t - mid, t + mid}) {
          if (at > .02 && at < .98)
            _number(canvas, points, c + Offset(cos(pi + pi * at), sin(pi + pi * at)) * (r - 30));
        }
        inner = reach;
      }
    }
    _needle(canvas, c, r, value);
    canvas.drawCircle(c, 22, Paint()..color = PantoColors.ink);
    canvas.drawCircle(c, 8, Paint()..color = Colors.white);
  }

  void _number(Canvas canvas, int points, Offset at) {
    final tp = TextPainter(
      text: TextSpan(
        text: '$points',
        style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  void _needle(Canvas canvas, Offset c, double r, double value) {
    final a = pi + pi * value;
    final dir = Offset(cos(a), sin(a)), side = Offset(-dir.dy, dir.dx);
    final tip = c + dir * (r - 52);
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
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.value != value || old.target != target || old.reveal != reveal;
}
