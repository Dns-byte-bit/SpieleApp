import 'dart:math';

import 'package:flutter/material.dart';

import '../game/game_mode.dart';
import 'figure.dart';

/// Farbige Wand mit Licht von links oben, passend zum Licht der 3D-Objekte.
class Stage extends StatelessWidget {
  const Stage({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 260),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: const Alignment(-.8, -1),
        end: const Alignment(.7, 1),
        colors: [Color.lerp(color, Colors.white, .13)!, color, Color.lerp(color, Colors.black, .14)!],
        stops: const [0, .42, 1],
      ),
    ),
    child: child,
  );
}

/// 3D-Objekt aus assets/objects. Liegt unter demselben Namen eine eigene
/// Figur in assets/figures, erscheint sie stattdessen.
class Prop extends StatelessWidget {
  const Prop(this.name, {super.key, required this.size});

  final String name;
  final double size;

  /// Rund um das Objekt liegt im Bild Platz für den Schatten.
  static const _margin = 1.62;

  static AssetImage image(String name) => AssetImage('assets/objects/$name.webp');

  /// Lädt alle Objekte vorab, damit beim Wechsel nichts aufblitzt.
  static void precache(BuildContext context) {
    for (final n in [for (final m in GameMode.values) m.name, 'right', 'timeup', 'win']) {
      precacheImage(image(n), context, onError: (_, __) {});
    }
    for (final n in ['jungle', 'goal', 'pawn_rot', 'pawn_blau', 'pawn_gruen', 'pawn_lila']) {
      precacheImage(AssetImage('assets/map/$n.webp'), context, onError: (_, __) {});
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Figure(
      name,
      fallback: OverflowBox(
        maxWidth: size * _margin,
        maxHeight: size * _margin,
        child: Image(
          image: image(name),
          width: size * _margin,
          height: size * _margin,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}

/// Macht ein Objekt zum Spielzeug: Antippen lässt es federn. Mit [entrance]
/// fällt es beim Erscheinen nach dieser Wartezeit an seinen Platz.
class Toy extends StatefulWidget {
  const Toy({super.key, required this.child, this.entrance});

  final Widget child;
  final Duration? entrance;

  @override
  State<Toy> createState() => _ToyState();
}

class _ToyState extends State<Toy> with TickerProviderStateMixin {
  late final _wobble = AnimationController(vsync: this, duration: const Duration(milliseconds: 700), value: 1);
  AnimationController? _drop;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wait = widget.entrance;
    if (wait == null || _drop != null || MediaQuery.disableAnimationsOf(context)) return;
    final total = wait + const Duration(milliseconds: 620);
    _drop = AnimationController(vsync: this, duration: total)..forward();
  }

  @override
  void dispose() {
    _wobble.dispose();
    _drop?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () {
      if (!MediaQuery.disableAnimationsOf(context)) _wobble.forward(from: 0);
    },
    child: AnimatedBuilder(
      animation: Listenable.merge([_wobble, _drop]),
      child: widget.child,
      builder: (context, child) {
        final w = _wobble.value, fade = (1 - w) * (1 - w);
        final turn = sin(w * pi * 5) * .13 * fade;
        final squash = 1 - sin(w * pi * 4 + pi / 2) * .10 * fade;
        var dy = 0.0, alpha = 1.0;
        if (_drop case final d?) {
          final ms = d.value * d.duration!.inMilliseconds - widget.entrance!.inMilliseconds;
          final t = (ms / 620).clamp(0.0, 1.0);
          dy = -MediaQuery.sizeOf(context).height * .7 * (1 - Curves.easeOutBack.transform(t));
          alpha = (t * 5).clamp(0.0, 1.0);
        }
        return Opacity(
          opacity: alpha,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.translationValues(0, dy, 0)
              ..rotateZ(turn)
              ..scaleByDouble(2 - squash, squash, 1, 1),
            child: child,
          ),
        );
      },
    ),
  );
}
