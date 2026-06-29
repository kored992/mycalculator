import 'package:flutter/material.dart';

import '../logic/calculator_controller.dart';
import '../logic/calculator_engine.dart';
import '../widgets/calc_palette.dart';
import '../widgets/calculator_display.dart';
import '../widgets/keypad.dart';

/// The calculator home screen. Owns the [CalculatorController] and rebuilds the
/// display + keypad whenever the controller notifies a change.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorController _controller = CalculatorController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CalcPalette.bodyEdge,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: CalcPalette.body,
                borderRadius: BorderRadius.circular(20),
              ),
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  return Column(
                    children: [
                      // The LCD takes a fixed slice of the height.
                      Expanded(
                        flex: 3,
                        child: CalculatorDisplay(
                          expression: _controller.expression,
                          cursor: _controller.cursor,
                          result: _controller.result,
                          isFinal: _controller.isFinal,
                          error: _controller.error,
                          angleLabel:
                              _controller.angle == AngleUnit.deg ? 'DEG' : 'RAD',
                          shift: _controller.shift,
                          alpha: _controller.alpha,
                          hyp: _controller.hyp,
                          hasMemory: _controller.hasMemory,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // The keypad fills the rest.
                      Expanded(
                        flex: 8,
                        child: Keypad(
                          onKey: _controller.press,
                          shift: _controller.shift,
                          alpha: _controller.alpha,
                          hyp: _controller.hyp,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
