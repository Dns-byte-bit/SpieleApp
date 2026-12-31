import 'package:flutter/material.dart';

import '../game/look.dart';
import 'head.dart';
import 'prop.dart';
import 'theme.dart';
import 'widgets.dart';

/// Rahmen der Spiele ohne Teams: oben Pause und Runde, unten die Knöpfe. Der
/// Inhalt dazwischen steht mittig und lässt sich schieben, wenn er nicht passt.
class SoloFrame extends StatelessWidget {
  const SoloFrame({
    super.key,
    required this.color,
    required this.title,
    required this.step,
    required this.onLeave,
    this.onRefresh,
    this.refreshLabel = '',
    required this.buttons,
    required this.children,
  });

  final Color color;

  /// Fehlt am Ende des Spiels. Dann darf man ohne Nachfrage zurück.
  final String? title;

  /// Ändert sich mit jedem Schritt, damit der Inhalt wieder oben anfängt.
  final Object step;
  final VoidCallback onLeave;
  final VoidCallback? onRefresh;
  final String refreshLabel;
  final List<Widget> buttons, children;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: title == null,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) onLeave();
    },
    child: Scaffold(
      body: Stage(
        color: color,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  children: [
                    if (title case final t?)
                      Row(
                        children: [
                          RoundIcon(Icons.pause_rounded, label: 'Pause', onPressed: onLeave),
                          Expanded(
                            child: Text(
                              t,
                              textAlign: TextAlign.center,
                              style: pantoText(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ),
                          if (onRefresh != null)
                            RoundIcon(Icons.refresh_rounded, label: refreshLabel, onPressed: onRefresh!)
                          else
                            const SizedBox(width: 48),
                        ],
                      ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) => SingleChildScrollView(
                          key: ValueKey(step),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: box.maxHeight),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: children),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...buttons,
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

/// Karte zum heimlichen Anschauen, über deren Rand der Kopf des Spielers
/// schaut. Von außen sieht sie bei jedem Inhalt gleich aus.
class PeekCard extends StatelessWidget {
  const PeekCard({
    super.key,
    required this.look,
    required this.open,
    required this.seen,
    required this.onTap,
    required this.child,
  });

  final Look look;
  final bool open, seen;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).height < 700;
    final head = small ? 92.0 : 170.0;
    return Column(
      children: [
        SizedBox(
          height: head * .74,
          child: OverflowBox(
            alignment: Alignment.topCenter,
            maxHeight: head,
            child: Head(look, size: head, disc: false),
          ),
        ),
        Semantics(
          button: true,
          hint: open ? 'Zudecken' : null,
          child: Material(
            color: PantoColors.paper,
            borderRadius: BorderRadius.circular(32),
            child: InkWell(
              borderRadius: BorderRadius.circular(32),
              onTap: onTap,
              child: SizedBox(
                height: small ? 112 : 210,
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Center(
                    child: open
                        ? child
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.touch_app_rounded, size: 44, color: PantoColors.ink),
                              const SizedBox(height: 8),
                              Text(
                                seen ? 'Nochmal anschauen' : 'Antippen zum Anschauen',
                                textAlign: TextAlign.center,
                                style: pantoText(fontSize: 20, fontWeight: FontWeight.w700, color: PantoColors.ink),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
