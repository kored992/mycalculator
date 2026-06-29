import 'package:flutter_test/flutter_test.dart';

import 'package:mycalculator/logic/calculator_controller.dart';
import 'package:mycalculator/logic/calculator_engine.dart';
import 'package:mycalculator/main.dart';

void main() {
  group('CalculatorEngine', () {
    final engine = CalculatorEngine();

    test('basic arithmetic', () {
      expect(engine.evaluate('2+2', angle: AngleUnit.deg), 4);
      expect(engine.evaluate('2017+1', angle: AngleUnit.deg), 2018);
      expect(engine.evaluate('(2+3)×4', angle: AngleUnit.deg), 20);
      expect(engine.evaluate('10÷4', angle: AngleUnit.deg), 2.5);
    });

    test('trig in degrees', () {
      expect(engine.evaluate('sin(30)', angle: AngleUnit.deg),
          closeTo(0.5, 1e-9));
      expect(engine.evaluate('cos(60)', angle: AngleUnit.deg),
          closeTo(0.5, 1e-9));
      expect(engine.evaluate('tan(45)', angle: AngleUnit.deg), closeTo(1, 1e-9));
    });

    test('trig in radians', () {
      expect(engine.evaluate('sin(0)', angle: AngleUnit.rad), closeTo(0, 1e-9));
    });

    test('inverse trig returns degrees', () {
      expect(engine.evaluate('arcsin(1)', angle: AngleUnit.deg),
          closeTo(90, 1e-9));
    });

    test('logs', () {
      expect(
          engine.evaluate('log(100)', angle: AngleUnit.deg), closeTo(2, 1e-9));
      expect(
          engine.evaluate('ln(e^2)', angle: AngleUnit.deg), closeTo(2, 1e-9));
    });

    test('scientific notation via EXP', () {
      expect(engine.evaluate('2E3', angle: AngleUnit.deg), 2000);
      expect(
          engine.evaluate('2E-3', angle: AngleUnit.deg), closeTo(0.002, 1e-12));
    });

    test('Ans substitution', () {
      expect(engine.evaluate('Ans+1', angle: AngleUnit.deg, ans: 41), 42);
    });

    test('auto-closes parentheses', () {
      expect(
          engine.evaluate('sin(30', angle: AngleUnit.deg), closeTo(0.5, 1e-9));
    });

    test('invalid expression throws', () {
      expect(() => engine.evaluate('2++', angle: AngleUnit.deg),
          throwsA(isA<CalculatorException>()));
    });
  });

  group('CalculatorController', () {
    test('builds an expression and evaluates it', () {
      final c = CalculatorController();
      for (final key in ['2', '0', '1', '7', '+', '1']) {
        c.press(key);
      }
      expect(c.expression, '2017+1');
      c.press('=');
      expect(c.result, '2018');
      expect(c.ans, 2018);
    });

    test('AC clears everything', () {
      final c = CalculatorController();
      c.press('5');
      c.press('AC');
      expect(c.expression, '');
      expect(c.result, '');
    });

    test('DEL removes the char before the cursor', () {
      final c = CalculatorController();
      c.press('1');
      c.press('2');
      c.press('DEL');
      expect(c.expression, '1');
    });
  });

  testWidgets('app renders the keypad', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('SHIFT'), findsOneWidget);
    expect(find.text('sin'), findsOneWidget);
    expect(find.text('='), findsOneWidget);
  });
}
