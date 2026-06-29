import 'package:flutter/material.dart';

/// Central colour palette so the screen, keypad and buttons stay consistent.
/// Tuned to match the Casio-style reference design (dark body, light-green LCD).
class CalcPalette {
  CalcPalette._();

  /// Calculator body background.
  static const Color body = Color(0xFF2C2C2E);
  static const Color bodyEdge = Color(0xFF1C1C1E);

  /// LCD screen.
  static const Color screen = Color(0xFFCBE0A6);
  static const Color screenBorder = Color(0xFFA9BE85);
  static const Color screenText = Color(0xFF2B3220);
  static const Color screenFaint = Color(0xFF6A7355);

  /// Light grey upper "function" keys.
  static const Color function = Color(0xFF6E6E73);
  static const Color functionText = Color(0xFFF5F5F7);

  /// Dark lower keys (digits and operators).
  static const Color dark = Color(0xFF3A3A3C);
  static const Color darkText = Color(0xFFF5F5F7);

  /// Accent for the equals key.
  static const Color accent = Color(0xFF2A2A2C);
  static const Color accentText = Color(0xFFFFFFFF);

  /// SHIFT / ALPHA modifier keys.
  static const Color shift = Color(0xFFD9C400);
  static const Color shiftText = Color(0xFF20200A);
  static const Color alpha = Color(0xFFC0392B);
  static const Color alphaText = Color(0xFFFFFFFF);
}
