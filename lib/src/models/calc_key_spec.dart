import 'package:flutter/material.dart';

import '../config.dart';

class CalcKeySpec {
  const CalcKeySpec({
    this.label,
    this.icon,
    this.textColor,
    this.iconColor,
    this.isAccent = false,
  });

  final String? label;
  final IconData? icon;
  final Color? textColor;
  final Color? iconColor;
  final bool isAccent;

  bool get isTopRow =>
      label == 'C' || label == '%' || label == Config.divide || icon != null;
}
