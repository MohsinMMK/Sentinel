import 'package:flutter/material.dart';

// Rose color extension since Flutter doesn't have it by default
MaterialColor getRoseColor() {
  return const MaterialColor(
    0xFFE11D48,
    <int, Color>{
      50: Color(0xFFFFF1F2),
      100: Color(0xFFFFE4E6),
      200: Color(0xFFFECDD3),
      300: Color(0xFFFDA4AF),
      400: Color(0xFFFB7185),
      500: Color(0xFFE11D48),
      600: Color(0xFFBE123C),
      700: Color(0xFF9F1239),
      800: Color(0xFF881337),
      900: Color(0xFF4C0519),
    },
  );
}

// Helper to get emerald color shades
MaterialColor getEmeraldColor() {
  return const MaterialColor(
    0xFF10B981,
    <int, Color>{
      50: Color(0xFFECFDF5),
      100: Color(0xFFD1FAE5),
      200: Color(0xFFA7F3D0),
      300: Color(0xFF6EE7B7),
      400: Color(0xFF34D399),
      500: Color(0xFF10B981),
      600: Color(0xFF059669),
      700: Color(0xFF047857),
      800: Color(0xFF065F46),
      900: Color(0xFF064E3B),
    },
  );
}
