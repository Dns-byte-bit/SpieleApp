import 'package:flutter/material.dart';

import '../game/game.dart';
import '../utils/vibration_helper.dart';
import 'theme.dart';

/// Großer runder Knopf. Weiß ist die Hauptaktion auf farbiger Fläche.
class PillButton extends StatefulWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 72,
    this.fontSize = 24,
    this.color = PantoColors.paper,
    this.textColor = PantoColors.ink,
  });

  /// Hauptaktion auf weißem Grund.
  const PillButton.ink({super.key, required this.label, required this.onPressed, this.height = 64, this.fontSize = 21})
    : color = PantoColors.ink,
      textColor = PantoColors.paper;

  /// Nebenaktion auf farbiger Fläche, in der Schriftfarbe [on] der Fläche.
  const PillButton.quiet({
    super.key,
    required this.label,
    required this.onPressed,
    required Color on,
    this.height = 72,
    this.fontSize = 19,
  }) : color = const Color(0x38000000),
       textColor = on;

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final double fontSize;
  final Color color;
  final Color textColor;

  @override
  State<PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<PillButton> {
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
          child: AnimatedScale(
            scale: _down ? .95 : 1,
            duration: Duration(milliseconds: _down ? 60 : 180),
            curve: Curves.easeOutCubic,
            child: Opacity(
              opacity: on ? 1 : .45,
              child: Container(
                height: widget.height,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: ShapeDecoration(
                  color: widget.color,
                  shape: StadiumBorder(
                    side: _focused ? BorderSide(color: widget.textColor, width: 3) : BorderSide.none,
                  ),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      style: pantoText(
                        fontSize: widget.fontSize,
                        fontWeight: FontWeight.w700,
                        color: widget.textColor,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Symbolknopf mit 48 Punkt Trefferfläche.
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
    icon: Icon(icon, size: 28),
    style: IconButton.styleFrom(
      minimumSize: const Size.square(48),
      foregroundColor: color,
      disabledForegroundColor: color.withValues(alpha: .3),
    ),
  );
}

/// Setzt einen Begriff so groß wie möglich, ohne Wörter zu zerreißen.
class BigWord extends StatelessWidget {
  const BigWord(this.text, {super.key, this.max = 64, this.min = 12, this.color = PantoColors.ink});

  final String text;
  final double max;
  final double min;
  final Color color;

  static TextStyle _style(double size, Color color) =>
      pantoText(fontSize: size, fontWeight: FontWeight.w900, color: color, height: 1.02, letterSpacing: 0);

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
        if (fitsHeight && tp.width <= box.maxWidth - 1) break;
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
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: PantoColors.teams[team.colorIndex],
      border: Border.all(color: Colors.white, width: 2.5),
    ),
  );
}

/// Tabelle der Teams, führendes Team zuerst.
class ScoreList extends StatelessWidget {
  const ScoreList(this.teams, {super.key, this.highlight = const [], required this.unit});

  final List<Team> teams;
  final List<Team> highlight;

  /// Einzahl und Mehrzahl, etwa Punkt und Punkte.
  final (String, String) unit;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final t in teams)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: highlight.contains(t) ? PantoColors.paper : const Color(0x38000000),
            borderRadius: BorderRadius.circular(30),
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
                  style: pantoText(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: highlight.contains(t) ? PantoColors.ink : Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${t.score} ${t.score == 1 ? unit.$1 : unit.$2}',
                style: pantoText(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: highlight.contains(t) ? PantoColors.ink : Colors.white,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// Auswahlfeld in einem Bogen: Zeit, Strecke, Kategorien.
class PickChip extends StatelessWidget {
  const PickChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : PantoColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? PantoColors.ink : PantoColors.mist,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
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
          PillButton.ink(label: 'Weiterspielen', onPressed: () => Navigator.pop(context, false)),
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
