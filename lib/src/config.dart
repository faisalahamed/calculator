import 'package:flutter/material.dart';

import 'models/calc_key_spec.dart';

class Config {
  static const Color background = Color(0xFF050505);
  static const Color keySurface = Color(0xFF181818);
  static const Color keySurfaceSoft = Color(0xFF141414);
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFF93939A);
  static const Color accent = Color(0xFF2F7BFF);
  static const Color accentSoft = Color(0xFF5B97FF);
  static const Color danger = Color(0xFFFF725E);

  static const String divide = '\u00F7';
  static const String multiply = '\u00D7';
  static const String minus = '\u2212';

  static const List<List<CalcKeySpec>> rows = [
    [
      CalcKeySpec(label: 'C', textColor: danger),
      CalcKeySpec(label: '%', textColor: accentSoft),
      CalcKeySpec(icon: Icons.backspace_outlined, iconColor: accentSoft),
      CalcKeySpec(label: divide, textColor: accentSoft),
    ],
    [
      CalcKeySpec(label: '7'),
      CalcKeySpec(label: '8'),
      CalcKeySpec(label: '9'),
      CalcKeySpec(label: multiply, textColor: accentSoft),
    ],
    [
      CalcKeySpec(label: '4'),
      CalcKeySpec(label: '5'),
      CalcKeySpec(label: '6'),
      CalcKeySpec(label: minus, textColor: accentSoft),
    ],
    [
      CalcKeySpec(label: '1'),
      CalcKeySpec(label: '2'),
      CalcKeySpec(label: '3'),
      CalcKeySpec(label: '+', textColor: accentSoft),
    ],
    [
      CalcKeySpec(icon: Icons.copy_rounded, iconColor: accentSoft),
      CalcKeySpec(label: '0'),
      CalcKeySpec(label: '.'),
      CalcKeySpec(label: '=', textColor: Colors.white, isAccent: true),
    ],
  ];
}
