import 'package:flutter/material.dart';

abstract final class AppColors {
  static const MaterialColor primary = MaterialColor(0xFF8B1DC1, <int, Color>{
    50: Color(0xFFF4EDF8),
    100: Color(0xFFD1A7E6),
    200: Color(0xFFB255E1),
    300: Color(0xFF8B1DC1),
    400: Color(0xFF511B6C),
    500: Color(0xFF1E062A),
    600: Color(0xFF1C0D23),
    700: Color(0xFF1D0D24),
    800: Color(0xFF1D0E25),
    900: Color(0xFF1D0E25),
  });

  static const MaterialColor neutral = MaterialColor(0xFF727272, <int, Color>{
    50: Color(0xFFF2F2F2),
    100: Color(0xFFC7C7C7),
    200: Color(0xFF9D9D9D),
    300: Color(0xFF727272),
    400: Color(0xFF474747),
    500: Color(0xFF1C1C1C),
    600: Color(0xFF1B1B1B),
    700: Color(0xFF1B1B1B),
    800: Color(0xFF1A1A1A),
    900: Color(0xFF1A1A1A),
  });
}
