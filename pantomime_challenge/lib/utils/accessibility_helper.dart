import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// Helper-Klasse für Accessibility-Features
class AccessibilityHelper {
  /// Fügt Semantik-Labels zu einem Widget hinzu
  static Widget addSemantics({
    required Widget child,
    required String label,
    String? hint,
    bool? button,
    bool? header,
    bool? image,
    VoidCallback? onTap,
  }) {
    return Semantics(
      label: label,
      hint: hint,
      button: button ?? false,
      header: header ?? false,
      image: image ?? false,
      onTap: onTap,
      child: child,
    );
  }

  /// Erstellt ein barrierefreies Button-Widget
  static Widget accessibleButton({
    required Widget child,
    required String label,
    String? hint,
    required VoidCallback onPressed,
  }) {
    return Semantics(
      label: label,
      hint: hint,
      button: true,
      onTap: onPressed,
      child: child,
    );
  }

  /// Erstellt ein barrierefreies Text-Widget
  static Widget accessibleText({
    required String text,
    String? label,
    bool header = false,
  }) {
    return Semantics(
      label: label ?? text,
      header: header,
      child: Text(text),
    );
  }

  /// Prüft ob Screen-Reader aktiv ist
  static bool isScreenReaderEnabled(BuildContext context) {
    return MediaQuery.of(context).accessibleNavigation;
  }

  /// Minimum Touch-Target-Größe (48x48 dp laut Material Design)
  static const double minTouchTargetSize = 48.0;

  /// Erstellt ein Widget mit minimaler Touch-Target-Größe
  static Widget ensureMinTouchTarget({
    required Widget child,
    double? minSize,
    VoidCallback? onTap,
  }) {
    final size = minSize ?? minTouchTargetSize;
    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Center(child: child),
        ),
      ),
    );
  }

  /// Fügt einen Kontrast-freundlichen Rahmen hinzu
  static Widget withContrastBorder({
    required Widget child,
    Color? borderColor,
    double? borderWidth,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: borderColor ?? Colors.black,
          width: borderWidth ?? 2.0,
        ),
      ),
      child: child,
    );
  }
}

