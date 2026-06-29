import 'package:flutter/material.dart';

import 'calc_palette.dart';

/// The light-green LCD panel: status indicators on top, the expression with a
/// caret, and the large right-aligned result below.
class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.cursor,
    required this.result,
    required this.isFinal,
    required this.error,
    required this.angleLabel,
    required this.shift,
    required this.alpha,
    required this.hyp,
    required this.hasMemory,
  });

  final String expression;
  final int cursor;
  final String result;
  final bool isFinal;
  final String? error;
  final String angleLabel;
  final bool shift;
  final bool alpha;
  final bool hyp;
  final bool hasMemory;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: CalcPalette.screen,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: CalcPalette.screenBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _indicators(),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: _expressionText(),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.centerRight,
            child: _resultText(),
          ),
        ],
      ),
    );
  }

  Widget _indicators() {
    final tags = <String>[
      if (shift) 'S',
      if (alpha) 'A',
      if (hyp) 'hyp',
      if (hasMemory) 'M',
    ];
    return Row(
      children: [
        Text(
          tags.join('  '),
          style: const TextStyle(
            color: CalcPalette.screenFaint,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const Spacer(),
        Text(
          angleLabel,
          style: const TextStyle(
            color: CalcPalette.screenFaint,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _expressionText() {
    const style = TextStyle(
      color: CalcPalette.screenText,
      fontSize: 22,
      height: 1.2,
    );
    // Render a caret at the cursor position unless we are showing a final answer.
    if (isFinal) {
      return Text(expression, style: style);
    }
    final safeCursor = cursor.clamp(0, expression.length);
    final before = expression.substring(0, safeCursor);
    final after = expression.substring(safeCursor);
    return RichText(
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: before),
          const TextSpan(
            text: '|',
            style: TextStyle(
              color: CalcPalette.screenText,
              fontWeight: FontWeight.w300,
            ),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }

  Widget _resultText() {
    if (error != null) {
      return Text(
        error!,
        style: const TextStyle(
          color: Color(0xFF8B2E2E),
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      );
    }
    if (result.isEmpty) return const SizedBox.shrink();
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Text(
        result,
        maxLines: 1,
        style: TextStyle(
          // The live preview is shown lighter than a locked `=` answer.
          color: isFinal ? CalcPalette.screenText : CalcPalette.screenFaint,
          fontSize: 44,
          fontWeight: isFinal ? FontWeight.w500 : FontWeight.w400,
        ),
      ),
    );
  }
}
