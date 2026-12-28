import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Plätze für die Figur. Die Bilder liegen in assets/figures und dürfen
/// fehlen, siehe assets/figures/LIESMICH.md.
abstract final class Figures {
  static final Map<String, String> _files = {};

  static Future<void> initialize() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    register(manifest.listAssets());
  }

  static void register(Iterable<String> assets) {
    _files.clear();
    final pattern = RegExp(r'^assets/figures/([a-z]+)\.(png|webp|gif)$');
    for (final path in assets) {
      final m = pattern.firstMatch(path);
      if (m != null) _files[m.group(1)!] = path;
    }
  }

  static String? path(String slot) => _files[slot];
  static bool has(String slot) => _files.containsKey(slot);
}

/// Zeigt die Figur für [slot] mit weichem Bodenschatten, sonst [fallback].
class Figure extends StatefulWidget {
  const Figure(this.slot, {super.key, this.fallback = const SizedBox.shrink()});

  final String slot;
  final Widget fallback;

  @override
  State<Figure> createState() => _FigureState();
}

class _FigureState extends State<Figure> {
  ImageProvider? _image;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(Figure old) {
    super.didUpdateWidget(old);
    if (old.slot != widget.slot) {
      _image?.evict();
      _load();
    }
  }

  void _load() {
    final path = Figures.path(widget.slot);
    _image = path == null ? null : AssetImage(path);
  }

  @override
  void dispose() {
    // Damit eine einmalige Animation beim nächsten Mal wieder von vorn läuft.
    _image?.evict();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    if (image == null) return widget.fallback;
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: const _ShadowPainter(),
        child: Image(
          image: image,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) => widget.fallback,
        ),
      ),
    );
  }
}

class _ShadowPainter extends CustomPainter {
  const _ShadowPainter();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawOval(
    Rect.fromCenter(
      center: Offset(size.width * .5, size.height * .88),
      width: size.width * .5,
      height: size.height * .065,
    ),
    Paint()
      ..color = const Color(0x400A0430)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * .022),
  );

  @override
  bool shouldRepaint(_ShadowPainter old) => false;
}
