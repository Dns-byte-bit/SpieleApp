import 'package:flutter/material.dart';

import '../game/look.dart';
import '../services/player_names.dart';
import '../ui/head.dart';
import '../ui/prop.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

enum _Part {
  skin('Haut'),
  hair('Haare'),
  tone('Farbe'),
  extra('Extras');

  const _Part(this.label);

  final String label;
}

/// Hier macht jemand den Kopf zu seinem eigenen. Jede Auswahl zeigt den Kopf
/// so, wie er damit aussieht, und gilt sofort.
class LookSheet extends StatefulWidget {
  const LookSheet(this.name, {super.key});

  final String name;

  @override
  State<LookSheet> createState() => _LookSheetState();
}

class _LookSheetState extends State<LookSheet> {
  late Look _look = PlayerNames().lookOf(widget.name);
  _Part _part = _Part.skin;

  void _pick(Look l) {
    PlayerNames().setLook(widget.name, l);
    setState(() {
      _look = l;
      if (_part == _Part.tone && !l.usesTone) _part = _Part.hair;
    });
  }

  List<(String, Look)> get _options => switch (_part) {
    _Part.skin => [for (final (i, l) in Look.skins.indexed) (l, _look.copyWith(skin: i))],
    _Part.hair => [for (final e in Look.hairs.entries) (e.value, _look.copyWith(hair: e.key))],
    _Part.tone => [for (final (i, l) in Look.tones.keys.indexed) (l, _look.copyWith(tone: i))],
    _Part.extra => [for (final e in Look.extras.entries) (e.value, _look.copyWith(extra: e.key))],
  };

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).height < 700;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Toy(child: Head(_look, size: small ? 104 : 150)),
        ),
        const SizedBox(height: 8),
        Text(
          widget.name,
          textAlign: TextAlign.center,
          style: pantoText(fontSize: 28, fontWeight: FontWeight.w900, color: PantoColors.ink),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final p in _Part.values)
              if (p != _Part.tone || _look.usesTone) Expanded(child: _tab(p)),
          ],
        ),
        const SizedBox(height: 14),
        // Gleich hoch für alle Reiter, damit beim Wechsel nichts springt.
        SizedBox(
          height: small ? 156 : 252,
          child: SingleChildScrollView(
            key: ValueKey(_part),
            child: LayoutBuilder(
              builder: (context, box) {
                final n = _part == _Part.skin ? 5 : 4, size = (box.maxWidth - 8 * (n - 1)) / n;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final (label, l) in _options) _option(label, l, size.clamp(0, 92).floorToDouble())],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
        PillButton.ink(label: 'Fertig', onPressed: () => Navigator.pop(context)),
        TextButton(
          onPressed: () {
            PlayerNames().remove(widget.name);
            Navigator.pop(context);
          },
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: Text(
            '${widget.name} entfernen',
            style: pantoText(fontWeight: FontWeight.w700, color: PantoColors.red),
          ),
        ),
      ],
    );
  }

  Widget _tab(_Part p) {
    final on = p == _part;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? PantoColors.ink : Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => setState(() => _part = p),
          child: SizedBox(
            height: 48,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  p.label,
                  style: pantoText(fontWeight: FontWeight.w700, color: on ? Colors.white : PantoColors.ink),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _option(String label, Look l, double size) => Semantics(
    button: true,
    selected: l == _look,
    label: label,
    excludeSemantics: true,
    onTap: () => _pick(l),
    child: GestureDetector(
      onTap: () => _pick(l),
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: l == _look ? PantoColors.ink : Colors.transparent, width: 3),
        ),
        child: Head(l, size: size - 16),
      ),
    ),
  );
}
