import 'package:math_expressions/math_expressions.dart';

class CalculatorService {
  /// Evaluates a mathematical expression string and returns a formatted result.
  static String evaluate(String expression) {
    try {
      final expr = expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('−', '-');
      final parser = Parser();
      final exp = parser.parse(expr);
      final cm = ContextModel();
      final eval = exp.evaluate(EvaluationType.REAL, cm) as double;
      return eval.toStringAsFixed(eval % 1 == 0 ? 0 : 2);
    } catch (_) {
      return 'Error';
    }
  }
}
