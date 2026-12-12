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

  static const MaterialColor neutral = MaterialColor(0xFF1C1C1C, <int, Color>{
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

  static const MaterialColor red = MaterialColor(0xFFFF7A7A, <int, Color>{
    50: Color(0xFFF9EBEB),
    100: Color(0xFFF6D9D9),
    200: Color(0xFFF3C7C7),
    300: Color(0xFFF1B3B3),
    400: Color(0xFFF19E9E),
    500: Color(0xFFFF7A7A),
    600: Color(0xFFFB2D2D),
    700: Color(0xFFD20404),
    800: Color(0xFF760E0E),
    900: Color(0xFF290A0A),
  });

  static const MaterialColor green = MaterialColor(0xFF9FFFB7, <int, Color>{
    50: Color(0xFFEBF9EF),
    100: Color(0xFFE0F7E5),
    200: Color(0xFFD4F5DC),
    300: Color(0xFFC7F3D2),
    400: Color(0xFFBAF2C8),
    500: Color(0xFF9FFFB7),
    600: Color(0xFF4DF677),
    700: Color(0xFF00E93A),
    800: Color(0xFF0E802A),
    900: Color(0xFF0A2912),
  });

  static const Color silver = Color(0xFFBEBEBE);
  static const Color gray = Color(0xFF7D7D7D);
  static const Color disabledGray = Color(0xFF535353);
  static const Color charcoal = Color(0xFF2F2F2F);
  static const Color darkCharcoal = Color(0xFF272727);

  static const Color deepViolet = Color(0xFF0F0023);
  static const Color lavender = Color(0xFFC293FF);
  static const Color lightLavender = Color(0xFFC291FF);
  static const Color brightViolet = Color(0xFFBB29FF);

  static const Color softErrorRed = Color(0xFFFF7A7A);
  static const Color coalErrorRed = Color(0xFFFF7676);
  static const Color errorRed = Color(0xFFFF6060);
}
