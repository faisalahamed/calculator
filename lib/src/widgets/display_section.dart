import 'package:flutter/material.dart';

import '../config.dart';

class DisplaySection extends StatelessWidget {
  const DisplaySection({
    super.key,
    required this.expression,
    required this.result,
  });

  final String expression;
  final String result;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final expressionFontSize = width > 500 ? 62.0 : 54.0;
    final resultFontSize = width > 500 ? 26.0 : 22.0;

    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            RichText(
              textAlign: TextAlign.right,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: expression,
                    style: TextStyle(
                      color: Config.textPrimary,
                      fontSize: expressionFontSize,
                      fontWeight: FontWeight.w300,
                      height: 1,
                      letterSpacing: -1.8,
                    ),
                  ),
                  TextSpan(
                    text: expression.isNotEmpty ? '|' : '',
                    style: TextStyle(
                      color: Config.accent,
                      fontSize: expressionFontSize,
                      fontWeight: FontWeight.w200,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              result,
              style: TextStyle(
                color: Config.textSecondary,
                fontSize: resultFontSize,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
