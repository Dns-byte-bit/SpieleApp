import 'package:flutter/material.dart';

import '../game/game.dart';
import '../game/game_mode.dart';
import '../utils/vibration_helper.dart';
import 'figure.dart';
import 'theme.dart';

/// Großer Knopf mit Kante, der sich beim Drücken senkt.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = PantoColors.yellow,
    this.edge = PantoColors.yellowDeep,
    this.textColor = PantoColors.ink,
    this.height = 68,
    this.fontSize = 24,
  });

  /// Zurückhaltende Variante für Nebenaktionen auf farbiger Fläche.
  const ChunkyButton.quiet({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 68,
    this.fontSize = 20,
  }) : color = PantoColors.paper,
       edge = const Color(0xFFCBC5E0),
       textColor = PantoColors.ink;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color edge;
  final Color textColor;
  final double height;
  final double fontSize;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  static const _depth = 6.0;
  bool _down = false;
  bool _focused = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  void _press() {
    VibrationHelper.lightImpact();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onPressed != null;
    final sink = _down ? _depth - 1 : 0.0;
    final r = BorderRadius.circular(widget.height * .36);
    return Semantics(
      button: true,
      enabled: on,
      label: widget.label,
      excludeSemantics: true,
      onTap: on ? _press : null,
      child: FocusableActionDetector(
        enabled: on,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _press())},
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: on ? (_) => _set(true) : null,
          onTapCancel: () => _set(false),
          onTapUp: (_) => _set(false),
          onTap: on ? _press : null,
          child: Opacity(
            opacity: on ? 1 : .5,
            child: SizedBox(
              height: widget.height + _depth,
              child: Stack(
                children: [
                  Positioned.fill(
                    top: _depth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: widget.edge, borderRadius: r),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 70),
                    left: 0,
                    right: 0,
                    top: sink,
                    height: widget.height,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: widget.color,
                        borderRadius: r,
                        border: _focused ? Border.all(color: PantoColors.ink, width: 3) : null,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            children: [
                              if (widget.icon != null) ...[
                                Icon(widget.icon, color: widget.textColor, size: widget.fontSize * 1.25),
                                const SizedBox(width: 8),
                              ],
                              Text(
                                widget.label,
                                maxLines: 1,
                                style: pantoText(
                                  fontSize: widget.fontSize,
                                  fontWeight: FontWeight.w700,
                                  color: widget.textColor,
                                  height: 1.1,
                                ),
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
          ),
        ),
      ),
    );
  }
}

/// Runder Symbolknopf mit 48 Punkt Trefferfläche.
class RoundIcon extends StatelessWidget {
  const RoundIcon(this.icon, {super.key, required this.label, required this.onPressed, this.color = Colors.white});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed == null
        ? null
        : () {
            VibrationHelper.selectionClick();
            onPressed!();
          },
    tooltip: label,
    icon: Icon(icon, color: color, size: 26),
    style: IconButton.styleFrom(minimumSize: const Size.square(48), backgroundColor: color.withValues(alpha: .14)),
  );
}

/// Setzt einen Begriff so groß wie möglich, ohne Wörter zu zerreißen.
class BigWord extends StatelessWidget {
  const BigWord(this.text, {super.key, this.max = 64, this.min = 20, this.color = PantoColors.ink});

  final String text;
  final double max;
  final double min;
  final Color color;

  static TextStyle _style(double size, Color color) =>
      pantoText(fontSize: size, fontWeight: FontWeight.w900, color: color, height: 1.04, letterSpacing: -size * .015);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      var size = max;
      final tp = TextPainter(textDirection: TextDirection.ltr, textAlign: TextAlign.center);
      for (; size > min; size -= 2) {
        tp.text = TextSpan(text: text, style: _style(size, color));
        tp.layout(maxWidth: box.maxWidth);
        final fitsHeight = tp.height <= box.maxHeight;
        tp.text = TextSpan(text: text.replaceAll(' ', '\n'), style: _style(size, color));
        tp.layout();
        if (fitsHeight && tp.width <= box.maxWidth) break;
      }
      tp.dispose();
      return Text(text, textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: _style(size, color));
    },
  );
}

class TeamDot extends StatelessWidget {
  const TeamDot(this.team, {super.key, this.size = 18});

  final Team team;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: PantoColors.teams[team.colorIndex]),
  );
}

/// Tabelle der Teams, führendes Team zuerst.
class ScoreList extends StatelessWidget {
  const ScoreList(this.teams, {super.key, this.highlight = const []});

  final List<Team> teams;
  final List<Team> highlight;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final t in teams)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: highlight.contains(t) ? PantoColors.paper : Colors.white.withValues(alpha: .82),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              TeamDot(t),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  t.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: PantoColors.ink),
                ),
              ),
              Text(
                '${t.score}',
                style: pantoText(fontSize: 26, fontWeight: FontWeight.w900, color: PantoColors.ink),
              ),
            ],
          ),
        ),
    ],
  );
}

/// Auswahlfeld in einem Bogen: Zeit, Runden, Kategorien.
class PickChip extends StatelessWidget {
  const PickChip({super.key, required this.label, required this.selected, required this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : PantoColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? PantoColors.cobalt : PantoColors.mist,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            VibrationHelper.selectionClick();
            onTap();
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 6)],
                Flexible(
                  child: Text(
                    label,
                    style: pantoText(fontWeight: FontWeight.w700, color: fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Weißer Bogen von unten.
Future<T?> showPantoSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: PantoColors.paper,
  constraints: const BoxConstraints(maxWidth: 560),
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
  builder: (context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(24, 28, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
    child: builder(context),
  ),
);

/// Fragt nach, bevor ein laufendes Spiel verloren geht.
Future<bool> confirmLeave(BuildContext context) async =>
    await showPantoSheet<bool>(
      context,
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pause',
            style: pantoText(fontSize: 32, fontWeight: FontWeight.w900, color: PantoColors.ink),
          ),
          const SizedBox(height: 4),
          Text('Wenn ihr aufhört, ist der Punktestand weg.', style: pantoText(color: PantoColors.muted)),
          const SizedBox(height: 24),
          ChunkyButton(label: 'Weiterspielen', onPressed: () => Navigator.pop(context, false)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: Text(
              'Spiel beenden',
              style: pantoText(fontWeight: FontWeight.w700, color: PantoColors.red),
            ),
          ),
        ],
      ),
    ) ??
    false;

/// Schriftzug mit derselben Kante wie die Knöpfe.
class Extruded extends StatelessWidget {
  const Extruded(this.text, {super.key, this.fontSize = 96, this.edge = PantoColors.cobaltDeep});

  final String text;
  final double fontSize;
  final Color edge;

  @override
  Widget build(BuildContext context) {
    final depth = fontSize * .085;
    return Padding(
      padding: EdgeInsets.only(bottom: depth),
      child: Text(
        text,
        textAlign: TextAlign.center,
        textScaler: TextScaler.noScaling,
        style:
            pantoText(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.05,
              letterSpacing: -fontSize * .035,
            ).copyWith(
              shadows: [for (var i = depth; i >= 1; i -= 1) Shadow(color: edge, offset: Offset(0, i))],
            ),
      ),
    );
  }
}

/// Bild eines Modus: die Figur, falls vorhanden, sonst sein Symbol als Taste.
class ModeEmblem extends StatelessWidget {
  const ModeEmblem(this.mode, {super.key, required this.size});

  final GameMode mode;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Figure(
      mode.name,
      fallback: Center(
        child: Container(
          width: size * .74,
          height: size * .74,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * .25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .16),
                offset: Offset(0, size * .12),
                blurRadius: size * .12,
              ),
              BoxShadow(color: Color.lerp(mode.color, Colors.black, .38)!, offset: Offset(0, size * .055)),
            ],
          ),
          child: Icon(mode.icon, size: size * .46, color: Color.lerp(mode.color, PantoColors.ink, mode.dark ? 0 : .45)),
        ),
      ),
    ),
  );
}
