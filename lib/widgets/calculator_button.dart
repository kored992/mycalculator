import 'package:flutter/material.dart';

import 'calc_palette.dart';

/// Visual categories of keys, each with its own colour treatment.
enum CalcButtonKind { shift, alpha, function, dark, accent }

/// A single reusable calculator key.
///
/// It renders a rounded, slightly raised button and reports taps. A key is
/// considered [active] when its modifier (SHIFT/ALPHA/hyp) is currently engaged,
/// which gives it a highlight ring.
class CalculatorButton extends StatelessWidget {
  const CalculatorButton({
    super.key,
    required this.label,
    required this.onTap,
    this.kind = CalcButtonKind.function,
    this.active = false,
  });

  final String label;
  final VoidCallback onTap;
  final CalcButtonKind kind;
  final bool active;

  Color get _background {
    switch (kind) {
      case CalcButtonKind.shift:
        return CalcPalette.shift;
      case CalcButtonKind.alpha:
        return CalcPalette.alpha;
      case CalcButtonKind.function:
        return CalcPalette.function;
      case CalcButtonKind.dark:
        return CalcPalette.dark;
      case CalcButtonKind.accent:
        return CalcPalette.accent;
    }
  }

  Color get _foreground {
    switch (kind) {
      case CalcButtonKind.shift:
        return CalcPalette.shiftText;
      case CalcButtonKind.alpha:
        return CalcPalette.alphaText;
      case CalcButtonKind.function:
        return CalcPalette.functionText;
      case CalcButtonKind.dark:
        return CalcPalette.darkText;
      case CalcButtonKind.accent:
        return CalcPalette.accentText;
    }
  }

  double get _fontSize {
    switch (kind) {
      case CalcButtonKind.dark:
      case CalcButtonKind.accent:
        return 22;
      case CalcButtonKind.shift:
      case CalcButtonKind.alpha:
        return 13;
      case CalcButtonKind.function:
        return 15;
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10);
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: _background,
        borderRadius: radius,
        elevation: 2,
        shadowColor: Colors.black54,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: active
                  ? Border.all(color: Colors.white, width: 2)
                  : Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _foreground,
                  fontSize: _fontSize,
                  fontWeight: kind == CalcButtonKind.dark ||
                          kind == CalcButtonKind.accent
                      ? FontWeight.w500
                      : FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
