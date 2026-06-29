import 'package:flutter/foundation.dart';

import 'calculator_engine.dart';

/// Holds all calculator state and reacts to key presses. The UI listens to this
/// [ChangeNotifier] and rebuilds whenever something changes.
class CalculatorController extends ChangeNotifier {
  final CalculatorEngine _engine = CalculatorEngine();

  // ---- State exposed to the UI -------------------------------------------

  /// The expression the user is building, using friendly display symbols.
  String expression = '';

  /// Caret position within [expression] (0..expression.length).
  int cursor = 0;

  /// The value shown in the large result area (already formatted).
  String result = '';

  /// True once `=` has been pressed: [result] is the locked answer.
  bool isFinal = false;

  /// Set when the last action produced an error (e.g. "Math ERROR").
  String? error;

  bool shift = false;
  bool alpha = false;
  bool hyp = false;

  AngleUnit angle = AngleUnit.deg;

  double ans = 0;
  double memory = 0;
  bool get hasMemory => memory != 0;

  // ---- History ------------------------------------------------------------

  final List<String> _history = [];
  int _historyIndex = 0;

  // Operators that, when pressed right after `=`, continue from the answer.
  static const Set<String> _operators = {'+', '-', '×', '÷'};

  bool _justEvaluated = false;

  // ---- Public entry point -------------------------------------------------

  /// Handles a key press. [id] is the logical key identifier from the keypad.
  void press(String id) {
    error = null;

    switch (id) {
      case 'SHIFT':
        shift = !shift;
        alpha = false;
        notifyListeners();
        return;
      case 'ALPHA':
        alpha = !alpha;
        shift = false;
        notifyListeners();
        return;
      case 'hyp':
        hyp = !hyp;
        notifyListeners();
        return;
      case 'MODE':
        angle = angle == AngleUnit.deg ? AngleUnit.rad : AngleUnit.deg;
        _clearModifiers();
        _refreshPreview();
        notifyListeners();
        return;
      case 'OFF':
        _allClear();
        ans = 0;
        memory = 0;
        notifyListeners();
        return;
      case 'AC':
        _allClear();
        notifyListeners();
        return;
      case 'DEL':
        _delete();
        return;
      case 'LEFT':
        if (cursor > 0) cursor--;
        notifyListeners();
        return;
      case 'RIGHT':
        if (cursor < expression.length) cursor++;
        notifyListeners();
        return;
      case 'UP':
        _recallHistory(-1);
        return;
      case 'DOWN':
        _recallHistory(1);
        return;
      case 'STO':
        _storeMemory();
        return;
      case '+M':
        _addToMemory();
        return;
      case '=':
        _evaluate();
        return;
      default:
        _handleInsert(id);
    }
  }

  // ---- Insertion ----------------------------------------------------------

  void _handleInsert(String id) {
    final token = _resolveToken(id);
    if (token == null) {
      _clearModifiers();
      notifyListeners();
      return;
    }

    // After pressing `=`, decide whether to continue or start fresh.
    if (_justEvaluated) {
      if (_operators.contains(token)) {
        expression = 'Ans';
        cursor = expression.length;
      } else {
        expression = '';
        cursor = 0;
      }
      isFinal = false;
      _justEvaluated = false;
    }

    expression = expression.substring(0, cursor) +
        token +
        expression.substring(cursor);
    cursor += token.length;

    _clearModifiers();
    _refreshPreview();
    notifyListeners();
  }

  /// Maps a key id (plus the active modifiers) to the text inserted into the
  /// expression. Returns null for keys that insert nothing.
  String? _resolveToken(String id) {
    switch (id) {
      case 'sin':
        if (shift) return 'arcsin(';
        if (hyp) return 'sinh(';
        return 'sin(';
      case 'cos':
        if (shift) return 'arccos(';
        if (hyp) return 'cosh(';
        return 'cos(';
      case 'tan':
        if (shift) return 'arctan(';
        if (hyp) return 'tanh(';
        return 'tan(';
      case 'log':
        return shift ? '10^(' : 'log(';
      case 'ln':
        return shift ? 'e^(' : 'ln(';
      case 'EXP':
        return shift ? 'π' : 'E';
      case '(-)':
        return '-';
      default:
        // Digits, '.', '(', ')', ',', '+', '-', '×', '÷', 'Ans'.
        return id;
    }
  }

  // ---- Editing helpers ----------------------------------------------------

  void _delete() {
    if (_justEvaluated) {
      // Treat DEL after `=` like starting to edit the previous expression.
      _justEvaluated = false;
      isFinal = false;
    }
    if (cursor > 0) {
      expression =
          expression.substring(0, cursor - 1) + expression.substring(cursor);
      cursor--;
    }
    _clearModifiers();
    _refreshPreview();
    notifyListeners();
  }

  void _allClear() {
    expression = '';
    cursor = 0;
    result = '';
    isFinal = false;
    _justEvaluated = false;
    _clearModifiers();
  }

  void _clearModifiers() {
    shift = false;
    alpha = false;
    hyp = false;
  }

  // ---- Evaluation ---------------------------------------------------------

  void _evaluate() {
    if (expression.trim().isEmpty) {
      _clearModifiers();
      notifyListeners();
      return;
    }
    try {
      final value = _engine.evaluate(
        expression,
        angle: angle,
        ans: ans,
        memory: memory,
      );
      ans = value;
      result = _format(value);
      isFinal = true;
      _justEvaluated = true;
      _pushHistory(expression);
    } catch (_) {
      error = 'Math ERROR';
    }
    _clearModifiers();
    notifyListeners();
  }

  /// Recomputes the live preview shown faintly while typing.
  void _refreshPreview() {
    if (expression.trim().isEmpty) {
      result = '';
      isFinal = false;
      return;
    }
    try {
      final value = _engine.evaluate(
        expression,
        angle: angle,
        ans: ans,
        memory: memory,
      );
      result = _format(value);
    } catch (_) {
      result = '';
    }
    isFinal = false;
  }

  // ---- Memory -------------------------------------------------------------

  /// Stores the current value into independent memory (STO key).
  void _storeMemory() {
    if (alpha) {
      // ALPHA + STO recalls memory by inserting the `M` token.
      alpha = false;
      _handleInsert('M');
      return;
    }
    memory = _currentValue();
    _clearModifiers();
    notifyListeners();
  }

  /// Adds the current value to memory (+M key); ALPHA + (+M) recalls M.
  void _addToMemory() {
    if (alpha) {
      alpha = false;
      _handleInsert('M');
      return;
    }
    memory += _currentValue();
    _clearModifiers();
    notifyListeners();
  }

  double _currentValue() {
    if (isFinal) return ans;
    try {
      return _engine.evaluate(expression,
          angle: angle, ans: ans, memory: memory);
    } catch (_) {
      return 0;
    }
  }

  // ---- History ------------------------------------------------------------

  void _pushHistory(String expr) {
    if (_history.isEmpty || _history.last != expr) {
      _history.add(expr);
    }
    _historyIndex = _history.length;
  }

  void _recallHistory(int direction) {
    if (_history.isEmpty) return;
    _historyIndex = (_historyIndex + direction).clamp(0, _history.length);
    if (_historyIndex == _history.length) {
      expression = '';
    } else {
      expression = _history[_historyIndex];
    }
    cursor = expression.length;
    _justEvaluated = false;
    _refreshPreview();
    notifyListeners();
  }

  // ---- Formatting ---------------------------------------------------------

  String _format(double value) {
    if (value == 0) return '0';

    final abs = value.abs();
    // Use scientific notation for very large / very small magnitudes.
    if (abs >= 1e12 || abs < 1e-9) {
      return _trimZeros(value.toStringAsExponential(6))
          .replaceAll('e', '×10^');
    }

    // Otherwise show up to 10 significant digits and trim trailing zeros.
    var text = value.toStringAsFixed(10);
    if (text.contains('.')) {
      text = text.replaceFirst(RegExp(r'0+$'), '');
      text = text.replaceFirst(RegExp(r'\.$'), '');
    }
    return text;
  }

  String _trimZeros(String exp) {
    final parts = exp.split('e');
    var mantissa = parts[0];
    if (mantissa.contains('.')) {
      mantissa = mantissa.replaceFirst(RegExp(r'0+$'), '');
      mantissa = mantissa.replaceFirst(RegExp(r'\.$'), '');
    }
    return '${mantissa}e${parts[1]}';
  }
}
