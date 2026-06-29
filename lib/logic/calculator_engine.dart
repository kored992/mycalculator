import 'package:math_expressions/math_expressions.dart';

/// The angle measurement mode used when evaluating trigonometric functions.
enum AngleUnit { deg, rad }

/// Thrown when an expression cannot be evaluated (syntax error, math error,
/// division by zero, etc). The UI turns this into a "Math ERROR" message.
class CalculatorException implements Exception {
  final String message;
  const CalculatorException(this.message);

  @override
  String toString() => 'CalculatorException: $message';
}

/// Pure calculation engine.
///
/// It takes the *display* string the user has been building (which uses
/// friendly symbols like `×`, `÷`, `π`, `sin(`, `Ans`, `E` …), rewrites it into
/// the grammar understood by the `math_expressions` package, and evaluates it.
///
/// The engine is completely stateless aside from the parser instance, so it can
/// be reused for both the live preview and the final `=` evaluation.
class CalculatorEngine {
  final GrammarParser _parser = GrammarParser();

  // Functions that take an angle as input. In degree mode their argument is
  // converted from degrees to radians.
  static const Set<String> _forwardTrig = {'sin', 'cos', 'tan'};

  // Inverse trig functions return an angle. In degree mode their result is
  // converted from radians to degrees. The parser spells these `arc*`.
  static const Set<String> _inverseTrig = {'arcsin', 'arccos', 'arctan'};

  // Hyperbolic functions are not provided by the parser, so we expand them into
  // their exponential definitions.
  static const Set<String> _hyperbolic = {'sinh', 'cosh', 'tanh'};

  // Functions that the parser understands directly; we only need to recurse
  // into their arguments.
  static const Set<String> _passthrough = {'ln', 'log', 'sqrt', 'abs', 'nrt'};

  /// Evaluates [display] and returns the numeric result.
  ///
  /// [ans] is the value of the previous answer (the `Ans` token) and [memory]
  /// is the value stored in independent memory (the `M` token).
  ///
  /// Throws a [CalculatorException] if the expression is invalid or the result
  /// is not a finite number.
  double evaluate(
    String display, {
    required AngleUnit angle,
    double ans = 0,
    double memory = 0,
  }) {
    final prepared = _prepare(display, angle);
    if (prepared.trim().isEmpty) return 0;

    final num value;
    try {
      final expression = _parser.parse(prepared);
      final context = ContextModel()
        ..bindVariableName('Ans', Number(ans))
        ..bindVariableName('M', Number(memory));
      value = RealEvaluator(context).evaluate(expression);
    } catch (_) {
      throw const CalculatorException('Syntax error');
    }

    if (value.isNaN || value.isInfinite) {
      throw const CalculatorException('Math error');
    }
    return value.toDouble();
  }

  /// Rewrites a friendly display string into parser grammar.
  String _prepare(String display, AngleUnit angle) {
    var s = display
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-') // unicode minus, just in case
        .replaceAll('π', 'pi');

    // Base-10 logarithm: the parser's `log` requires an explicit base.
    s = s.replaceAll('log(', 'log(10,');

    // Scientific notation: `2E3` -> `2*10^(3)`, `2E-3` -> `2*10^(-3)`.
    s = s.replaceAllMapped(
      RegExp(r'E(-?\d*\.?\d+)'),
      (m) => '*10^(${m[1]})',
    );

    // Make sure every '(' has a matching ')' so cursor-in-the-middle and
    // unfinished expressions still parse (Casio-style auto-close).
    s = _balanceParens(s);

    // Apply degree conversion and expand hyperbolic functions.
    return _transformFunctions(s, angle);
  }

  /// Appends any missing closing parentheses.
  String _balanceParens(String s) {
    var open = 0;
    for (final c in s.split('')) {
      if (c == '(') open++;
      if (c == ')') open--;
    }
    if (open > 0) s += ')' * open;
    return s;
  }

  /// Walks the (balanced) string and rewrites function calls that need special
  /// handling: degree conversion for trig, and exponential expansion for
  /// hyperbolic functions. Recurses into every argument.
  String _transformFunctions(String s, AngleUnit angle) {
    final out = StringBuffer();
    var i = 0;
    while (i < s.length) {
      final ch = s[i];
      if (_isLetter(ch)) {
        // Read the full identifier (e.g. `arcsin`, `pi`, `Ans`).
        var j = i;
        while (j < s.length && _isLetter(s[j])) {
          j++;
        }
        final name = s.substring(i, j);
        if (j < s.length && s[j] == '(' && _isKnownFunction(name)) {
          final close = _matchingParen(s, j);
          final inner = _transformFunctions(s.substring(j + 1, close), angle);
          out.write(_emitFunction(name, inner, angle));
          i = close + 1;
        } else {
          out.write(name);
          i = j;
        }
      } else {
        out.write(ch);
        i++;
      }
    }
    return out.toString();
  }

  bool _isKnownFunction(String name) =>
      _forwardTrig.contains(name) ||
      _inverseTrig.contains(name) ||
      _hyperbolic.contains(name) ||
      _passthrough.contains(name);

  /// Returns the index of the ')' matching the '(' at [openIndex].
  int _matchingParen(String s, int openIndex) {
    var depth = 0;
    for (var k = openIndex; k < s.length; k++) {
      if (s[k] == '(') depth++;
      if (s[k] == ')') {
        depth--;
        if (depth == 0) return k;
      }
    }
    return s.length - 1; // Should not happen on a balanced string.
  }

  String _emitFunction(String name, String inner, AngleUnit angle) {
    final degrees = angle == AngleUnit.deg;

    if (_forwardTrig.contains(name)) {
      return degrees ? '$name(($inner)*(pi/180))' : '$name($inner)';
    }
    if (_inverseTrig.contains(name)) {
      return degrees ? '($name($inner)*(180/pi))' : '$name($inner)';
    }
    if (_hyperbolic.contains(name)) {
      switch (name) {
        case 'sinh':
          return '((e^($inner)-e^(-($inner)))/2)';
        case 'cosh':
          return '((e^($inner)+e^(-($inner)))/2)';
        case 'tanh':
          return '((e^($inner)-e^(-($inner)))/(e^($inner)+e^(-($inner))))';
      }
    }
    // Pass-through functions (ln, log, sqrt, abs, nrt).
    return '$name($inner)';
  }

  bool _isLetter(String c) {
    final code = c.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }
}
