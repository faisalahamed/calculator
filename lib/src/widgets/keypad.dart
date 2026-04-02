import 'package:flutter/material.dart';

import '../models/calc_key_spec.dart';
import '../config.dart';
import '../styles.dart';

class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.rows,
    required this.compact,
    required this.onKeyPressed,
  });

  final List<List<CalcKeySpec>> rows;
  final bool compact;
  final void Function(CalcKeySpec) onKeyPressed;

  @override
  Widget build(BuildContext context) {
    final gap = compact ? 10.0 : 16.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final widthBasedSize = (constraints.maxWidth - (gap * 3)) / 4;
        final heightBasedSize = (constraints.maxHeight - (gap * 4)) / 5;
        final keySize = widthBasedSize < heightBasedSize
            ? widthBasedSize
            : heightBasedSize;
        final resolvedKeySize = keySize.clamp(50.0, compact ? 80.0 : 92.0);

        return Align(
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final row in rows) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final key in row)
                      CalculatorKey(
                        spec: key,
                        size: resolvedKeySize,
                        onPressed: onKeyPressed,
                      ),
                  ],
                ),
                if (row != rows.last) SizedBox(height: gap),
              ],
            ],
          ),
        );
      },
    );
  }
}

class CalculatorKey extends StatelessWidget {
  const CalculatorKey({
    super.key,
    required this.spec,
    required this.size,
    required this.onPressed,
  });

  final CalcKeySpec spec;
  final double size;
  final void Function(CalcKeySpec) onPressed;

  @override
  Widget build(BuildContext context) {
    final foreground = spec.textColor ?? Config.textPrimary;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: spec.isAccent
            ? null
            : (spec.isTopRow ? Config.keySurfaceSoft : Config.keySurface),
        gradient: spec.isAccent ? Styles.accentGradient : null,
        boxShadow: [
          BoxShadow(
            color: spec.isAccent ? Styles.accentShadow : Styles.defaultShadow,
            blurRadius: spec.isAccent ? 22 : 10,
            offset: Offset(0, spec.isAccent ? 10 : 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onPressed(spec),
          customBorder: const CircleBorder(),
          splashColor: Colors.white.withValues(alpha: 0.06),
          highlightColor: Colors.white.withValues(alpha: 0.03),
          child: Center(
            child: spec.icon != null
                ? Icon(
                    spec.icon,
                    color: spec.iconColor ?? foreground,
                    size: size * 0.34,
                  )
                : Text(
                    spec.label!,
                    style: TextStyle(
                      color: foreground,
                      fontSize: spec.isAccent ? size * 0.50 : size * 0.36,
                      fontWeight: spec.isAccent
                          ? FontWeight.w400
                          : FontWeight.w300,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
