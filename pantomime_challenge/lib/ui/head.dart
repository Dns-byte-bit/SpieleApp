import 'package:flutter/material.dart';

import '../game/look.dart';
import 'theme.dart';

enum Mood { smile, happy, shock }

/// Kopf eines Spielers, aus Schichten zusammengesetzt. [masked] setzt ihm die
/// Agenten-Maske auf, [disc] legt seine Farbe als Kreis dahinter.
class Head extends StatelessWidget {
  const Head(this.look, {super.key, required this.size, this.mood = Mood.smile, this.masked = false, this.disc = true});

  final Look look;
  final double size;
  final Mood mood;
  final bool masked, disc;

  static AssetImage _image(String name) => AssetImage('assets/heads/$name.webp');

  /// Lädt alle Teile vorab, damit ein Kopf nie stückweise erscheint.
  static void precache(BuildContext context) {
    for (final n in [
      for (var i = 0; i < Look.skins.length; i++) 'skin_$i',
      for (final m in Mood.values) 'face_${m.name}',
      for (final h in Look.hairs.keys)
        if (h.isNotEmpty) 'hair_$h',
      for (final e in Look.extras.keys)
        if (e.isNotEmpty) 'extra_$e',
      'extra_mask',
    ]) {
      precacheImage(_image(n), context, onError: (_, __) {});
    }
  }

  /// Färbt die hellgrauen Haare, Licht und Schatten bleiben erhalten.
  static ColorFilter _tint(Color c) {
    double k(double v) => v * 1.25 + .28;
    const o = -.12 * 255;
    return ColorFilter.matrix([k(c.r), 0, 0, 0, o, 0, k(c.g), 0, 0, o, 0, 0, k(c.b), 0, o, 0, 0, 0, 1, 0]);
  }

  @override
  Widget build(BuildContext context) {
    Widget layer(String name) => Image(
      image: _image(name),
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
    Widget dyed(String name) => ColorFiltered(colorFilter: _tint(look.toneColor), child: layer(name));
    final head = Stack(
      children: [
        layer('skin_${look.skin}'),
        layer('face_${mood.name}'),
        if (look.hasBeard) dyed('extra_${look.extra}'),
        if (look.hair.isNotEmpty) dyed('hair_${look.hair}'),
        if (look.extra.isNotEmpty && !look.hasBeard && !(masked && (look.extra == 'glasses' || look.extra == 'shades')))
          layer('extra_${look.extra}'),
        if (masked) layer('extra_mask'),
      ],
    );
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: disc
            ? DecoratedBox(
                decoration: BoxDecoration(color: look.wallColor, shape: BoxShape.circle),
                child: Transform.scale(scale: 1.14, child: head),
              )
            : head,
      ),
    );
  }
}

/// Kopf mit Namen darunter, zum Antippen. Immer drei nebeneinander.
class HeadGrid extends StatelessWidget {
  const HeadGrid({super.key, required this.people, required this.onTap, required this.color, this.hint});

  final List<(String, Look)> people;
  final ValueChanged<int> onTap;
  final Color color;
  final String? hint;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = (box.maxWidth.clamp(0, 420) - 16) / 3;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (final (i, (name, look)) in people.indexed)
            SizedBox(
              width: width,
              child: Semantics(
                button: true,
                hint: hint,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => onTap(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          Head(look, size: 72),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              name,
                              maxLines: 1,
                              style: pantoText(fontSize: 18, fontWeight: FontWeight.w700, color: color),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
