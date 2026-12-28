import 'package:flutter/material.dart';

/// Premium futuristic palette used throughout the app.
abstract final class AppColors {
  static const Color background = Color(0xFF080B12);
  static const Color cyan = Color(0xFF00E5FF);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color white = Color(0xFFFFFFFF);

  static const List<Color> titleGradient = <Color>[
    cyan,
    white,
    purple,
  ];

  static const List<Color> popupGradient = <Color>[
    white,
    cyan,
    Color(0xFFC4B5FD),
  ];
}
