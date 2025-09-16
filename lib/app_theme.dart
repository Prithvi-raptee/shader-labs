import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      sliderTheme: const SliderThemeData(
        overlayColor: Colors.transparent,
      ),
      scaffoldBackgroundColor: const Color(0xFF1a1a1a),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF2c2c2c),
      ),
    );
  }
}