import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'theme.dart';

/// Zeichenfläche für den Modus Zeichnen.
class DrawingPad extends StatefulWidget {
  const DrawingPad({super.key});

  @override
  State<DrawingPad> createState() => _DrawingPadState();
}

class _DrawingPadState extends State<DrawingPad> {
  static const _colors = [PantoColors.ink, PantoColors.cobalt, PantoColors.coral, Color(0xFF17A57A)];
  final List<(Color, List<Offset>)> _strokes = [];
  final _tick = ValueNotifier(0);
  Color _color = _colors.first;

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: ColoredBox(
            color: PantoColors.paper,
            child: GestureDetector(
              dragStartBehavior: DragStartBehavior.down,
              onPanStart: (d) {
                _strokes.add((_color, [d.localPosition]));
                _tick.value++;
              },
              onPanUpdate: (d) {
                _strokes.last.$2.add(d.localPosition);
                _tick.value++;
              },
              child: CustomPaint(painter: _PadPainter(_strokes, _tick), size: Size.infinite),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final c in _colors)
            Semantics(
              button: true,
              selected: c == _color,
              label: 'Farbe ${_colors.indexOf(c) + 1}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _color = c),
                child: SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: c == _color ? 38 : 26,
                      height: c == _color ? 38 : 26,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Letzten Strich löschen',
            onPressed: () {
              if (_strokes.isEmpty) return;
              _strokes.removeLast();
              _tick.value++;
            },
            icon: const Icon(Icons.undo_rounded, color: PantoColors.ink),
          ),
        ],
      ),
    ],
  );
}

class _PadPainter extends CustomPainter {
  _PadPainter(this.strokes, Listenable tick) : super(repaint: tick);

  final List<(Color, List<Offset>)> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (color, pts) in strokes) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (pts.length == 1) {
        canvas.drawCircle(pts.first, 3.5, Paint()..color = color);
        continue;
      }
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length - 1; i++) {
        final mid = (pts[i] + pts[i + 1]) / 2;
        path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
      }
      path.lineTo(pts.last.dx, pts.last.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_PadPainter old) => false;
}
