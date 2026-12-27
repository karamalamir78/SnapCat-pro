import 'package:flutter/material.dart';

class CamCatTheme {
  static const primary = Color(0xFFFF2D55); // أحمر Snapchat-like
  static const bg = Color(0xFF0A0A0C);
  static const surface = Color(0xFF17171B);

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(primary: primary, surface: surface),
        fontFamily: 'SFPro',
        sliderTheme: const SliderThemeData(
          activeTrackColor: primary,
          inactiveTrackColor: Colors.white24,
          thumbColor: Colors.white,
        ),
      );
}
