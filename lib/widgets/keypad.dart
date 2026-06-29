import 'package:flutter/material.dart';

import 'calculator_button.dart';

/// Describes a single key in the grid.
class _Key {
  const _Key(this.label, this.id, this.kind);
  final String label;
  final String id;
  final CalcButtonKind kind;
}

/// The 5×8 button grid, laid out to match the reference design.
class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.onKey,
    required this.shift,
    required this.alpha,
    required this.hyp,
  });

  /// Called with the logical key id when a button is tapped.
  final void Function(String id) onKey;
  final bool shift;
  final bool alpha;
  final bool hyp;

  static const _f = CalcButtonKind.function;
  static const _d = CalcButtonKind.dark;

  // The grid, row by row.
  static const List<List<_Key>> _rows = [
    [
      _Key('SHIFT', 'SHIFT', CalcButtonKind.shift),
      _Key('ALPHA', 'ALPHA', CalcButtonKind.alpha),
      _Key('←', 'LEFT', _f),
      _Key('→', 'RIGHT', _f),
      _Key('OFF', 'OFF', _f),
    ],
    [
      _Key('log', 'log', _f),
      _Key('ln', 'ln', _f),
      _Key('↑', 'UP', _f),
      _Key('↓', 'DOWN', _f),
      _Key('MODE', 'MODE', _f),
    ],
    [
      _Key('(-)', '(-)', _f),
      _Key('hyp', 'hyp', _f),
      _Key('sin', 'sin', _f),
      _Key('cos', 'cos', _f),
      _Key('tan', 'tan', _f),
    ],
    [
      _Key('STO', 'STO', _f),
      _Key('(', '(', _f),
      _Key(')', ')', _f),
      _Key(',', ',', _f),
      _Key('+M', '+M', _f),
    ],
    [
      _Key('7', '7', _d),
      _Key('8', '8', _d),
      _Key('9', '9', _d),
      _Key('DEL', 'DEL', _d),
      _Key('AC', 'AC', _d),
    ],
    [
      _Key('4', '4', _d),
      _Key('5', '5', _d),
      _Key('6', '6', _d),
      _Key('×', '×', _d),
      _Key('÷', '÷', _d),
    ],
    [
      _Key('1', '1', _d),
      _Key('2', '2', _d),
      _Key('3', '3', _d),
      _Key('+', '+', _d),
      _Key('-', '-', _d),
    ],
    [
      _Key('0', '0', _d),
      _Key('.', '.', _d),
      _Key('EXP', 'EXP', _d),
      _Key('Ans', 'Ans', _d),
      _Key('=', '=', CalcButtonKind.accent),
    ],
  ];

  bool _isActive(String id) {
    switch (id) {
      case 'SHIFT':
        return shift;
      case 'ALPHA':
        return alpha;
      case 'hyp':
        return hyp;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in _rows)
          Expanded(
            child: Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: CalculatorButton(
                      label: key.label,
                      kind: key.kind,
                      active: _isActive(key.id),
                      onTap: () => onKey(key.id),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
