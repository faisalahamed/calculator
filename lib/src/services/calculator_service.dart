import 'package:math_expressions/math_expressions.dart';

class CalculatorService {
  /// Evaluate sub-expression and return nullable double.
  static double? _evalToDouble(String expr) {
    try {
      final parser = ShuntingYardParser();
      final exp = parser.parse(expr);
      final cm = ContextModel();
      final eval = exp.evaluate(EvaluationType.REAL, cm);
      if (eval is num) return eval.toDouble();
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Evaluates a mathematical expression string and returns a formatted result.
  /// Supports percent semantics: `10% of 200` -> 20 and `50 + 10%` -> 55.
  static String evaluate(String expression) {
    try {
      var expr = expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('−', '-')
          .replaceAll(RegExp(r'\bof\b', caseSensitive: false), '*')
          .replaceAll(' ', '');

      // Handle percent occurrences.
      while (expr.contains('%')) {
        final pIndex = expr.indexOf('%');
        // find the start of the number before '%'
        var i = pIndex - 1;
        while (i >= 0 && (isDigitOrDot(expr.codeUnitAt(i)))) i--;
        final numStart = i + 1;
        final number = expr.substring(numStart, pIndex);
        if (number.isEmpty) return 'Error';

        // find operator before the number (if any)
        var opIndex = numStart - 1;
        while (opIndex >= 0 && expr[opIndex] == ' ') opIndex--;

        final op = opIndex >= 0 ? expr[opIndex] : null;

        final afterPercent = expr.substring(pIndex + 1);

        if (op == '+' || op == '-') {
          // left expression is everything before opIndex
          final leftExpr = opIndex > 0 ? expr.substring(0, opIndex) : '0';
          final leftVal = _evalToDouble(leftExpr);
          if (leftVal == null) return 'Error';
          final replacement = '($leftVal*$number/100)';
          expr = leftExpr + (op ?? '') + replacement + afterPercent;
        } else {
          // default: replace 'number%' with '(number/100)'
          final replacement = '(${number}/100)';
          expr = expr.substring(0, numStart) + replacement + afterPercent;
        }
      }

      final parser = ShuntingYardParser();
      final exp = parser.parse(expr);
      final cm = ContextModel();
      final result = exp.evaluate(EvaluationType.REAL, cm);
      if (result is num) {
        final val = result.toDouble();
        return val.toStringAsFixed(val % 1 == 0 ? 0 : 2);
      }
      return 'Error';
    } catch (_) {
      return 'Error';
    }
  }

  static bool isDigitOrDot(int codeUnit) {
    return (codeUnit >= 48 && codeUnit <= 57) || codeUnit == 46;
  }
}
