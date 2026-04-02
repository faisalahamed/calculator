import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'src/config.dart';
import 'src/models/calc_key_spec.dart';
import 'src/widgets/display_section.dart';
import 'src/widgets/keypad.dart';
import 'src/widgets/decorations.dart';
import 'src/widgets/history_page.dart';
import 'src/services/calculator_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Config.background,
      ),
      home: const CalculatorScreen(),
    );
  }
}

// Backwards-compat shim for tests that expect `MyApp`.
class MyApp extends CalculatorApp {
  const MyApp({super.key});
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  static const List<List<CalcKeySpec>> rows = Config.rows;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _result = '0';
  bool _showEquals = false;
  List<String> _history = [];
  bool _justCalculated = false;

  void _onKeyPressed(CalcKeySpec spec) {
    setState(() {
      if (spec.label != null) {
        if (spec.label == 'C') {
          _expression = '';
          _result = '0';
          _showEquals = false;
        } else if (spec.label == '=') {
          if (_expression.isNotEmpty &&
              !'+−×÷'.contains(_expression[_expression.length - 1])) {
            final res = CalculatorService.evaluate(_expression);
            _history = List.from(_history)..add('$_expression = $res');
            _expression = '';
            _result = res;
            _showEquals = false;
            _justCalculated = true;
          }
        } else if ('0123456789.'.contains(spec.label!)) {
          // If the previous action was a completed calculation and the user
          // starts typing a number, start a fresh expression using that digit.
          if (_justCalculated) {
            _expression = spec.label!;
            _justCalculated = false;
            _showEquals = false;
            _result = '0';
          } else {
            _expression += spec.label!;
            _showEquals = false;
          }
          // live-evaluate when there's at least one operator (including %)
          // and the expression doesn't end with a binary operator (+−×÷)
          if (_expression.isNotEmpty &&
              !'+−×÷'.contains(_expression[_expression.length - 1]) &&
              (_expression.contains('+') ||
                  _expression.contains('−') ||
                  _expression.contains('×') ||
                  _expression.contains('÷') ||
                  _expression.contains('%'))) {
            final live = CalculatorService.evaluate(_expression);
            _result = live;
          }
        } else if ('+−×÷%'.contains(spec.label!)) {
          // If user just pressed '=' and now pressed an operator, start a new
          // expression from the last result (e.g. "15" then user presses '+',
          // expression becomes "15+").
          if (_justCalculated && _result != 'Error') {
            _expression = _result + spec.label!;
            _justCalculated = false;
            _showEquals = false;
            return;
          }
          // If expression already has a full binary operation (a op b),
          // evaluate it and push to history, then start next operation using result.
          if (_expression.isNotEmpty &&
              !'+−×÷'.contains(_expression[_expression.length - 1])) {
            if (_expression.contains('+') ||
                _expression.contains('−') ||
                _expression.contains('×') ||
                _expression.contains('÷')) {
              // evaluate intermediate and keep the full input (append operator)
              final res = CalculatorService.evaluate(_expression);
              // update result for intermediate calculation but do NOT add to history
              _result = res;
              _expression +=
                  spec.label!; // keep original inputs, just add new operator
              _showEquals = false;
              if (spec.label == '%') {
                final live = CalculatorService.evaluate(_expression);
                _result = live;
              }
            } else {
              _expression += spec.label!;
              _showEquals = false;
              if (spec.label == '%') {
                final live = CalculatorService.evaluate(_expression);
                _result = live;
              }
            }
          } else if (_expression.isNotEmpty) {
            // replace trailing operator
            _expression =
                _expression.substring(0, _expression.length - 1) + spec.label!;
            if (_expression.endsWith('%')) {
              _result = CalculatorService.evaluate(_expression);
            }
          }
        }
      } else if (spec.icon == Icons.backspace_outlined) {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
          _showEquals = false;
          if (_expression.isNotEmpty &&
              !'+−×÷'.contains(_expression[_expression.length - 1]) &&
              (_expression.contains('+') ||
                  _expression.contains('−') ||
                  _expression.contains('×') ||
                  _expression.contains('÷') ||
                  _expression.contains('%'))) {
            _result = CalculatorService.evaluate(_expression);
          } else if (!_expression.contains('+') &&
              !_expression.contains('−') &&
              !_expression.contains('×') &&
              !_expression.contains('÷')) {
            _result = '0';
          }
        }
      } else if (spec.icon == Icons.history) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => HistoryPage(history: List.from(_history)),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth > 500 ? 26.0 : 18.0;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF020202), Color(0xFF080808), Color(0xFF020202)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            const Positioned(right: -70, top: 140, child: AmbientGlow()),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final orientation = MediaQuery.of(context).orientation;
                  final isLandscape = orientation == Orientation.landscape;
                  final isCompact = constraints.maxHeight < 760 || isLandscape;
                  final displayFraction = isLandscape
                      ? 0.18
                      : (isCompact ? 0.25 : 0.31);
                  final displayHeight = constraints.maxHeight * displayFraction;

                  return Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      isCompact ? 10 : 20,
                      horizontalPadding,
                      10,
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: isLandscape ? 4 : (isCompact ? 8 : 24),
                        ),
                        SizedBox(
                          height: displayHeight,
                          child: DisplaySection(
                            expression: _expression,
                            result: _result,
                            showEquals: _showEquals,
                            history: _history,
                            displayHeight: displayHeight,
                            onEdit: (val) {
                              setState(() {
                                _expression = val;
                                _showEquals = false;
                                _justCalculated = false;
                                if (_expression.isNotEmpty &&
                                    !'+−×÷'.contains(
                                      _expression[_expression.length - 1],
                                    )) {
                                  _result = CalculatorService.evaluate(
                                    _expression,
                                  );
                                } else if (!_expression.contains('+') &&
                                    !_expression.contains('−') &&
                                    !_expression.contains('×') &&
                                    !_expression.contains('÷')) {
                                  _result = '0';
                                }
                              });
                            },
                          ),
                        ),
                        SizedBox(
                          height: isLandscape ? 12 : (isCompact ? 18 : 32),
                        ),
                        Expanded(
                          child: Keypad(
                            rows: CalculatorScreen.rows,
                            compact: isCompact,
                            onKeyPressed: _onKeyPressed,
                          ),
                        ),
                        SizedBox(height: isLandscape ? 8 : 12),
                        HomeIndicator(height: isLandscape ? 3 : 5),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
