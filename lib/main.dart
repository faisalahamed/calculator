import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'src/config.dart';
import 'src/models/calc_key_spec.dart';
import 'src/widgets/display_section.dart';
import 'src/widgets/keypad.dart';
import 'src/widgets/decorations.dart';
import 'src/services/calculator_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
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

  void _onKeyPressed(CalcKeySpec spec) {
    setState(() {
      if (spec.label != null) {
        if (spec.label == 'C') {
          _expression = '';
          _result = '0';
        } else if (spec.label == '=') {
          _result = CalculatorService.evaluate(_expression);
        } else if ('0123456789.'.contains(spec.label!)) {
          _expression += spec.label!;
        } else if ('+−×÷%'.contains(spec.label!)) {
          if (_expression.isNotEmpty &&
              !'+−×÷%'.contains(_expression[_expression.length - 1])) {
            _expression += spec.label!;
          } else if (_expression.isNotEmpty) {
            _expression =
                _expression.substring(0, _expression.length - 1) + spec.label!;
          }
        }
      } else if (spec.icon == Icons.backspace_outlined) {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (spec.icon == Icons.copy_rounded) {
        Clipboard.setData(ClipboardData(text: _result));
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
