import 'package:flutter/material.dart';

class AppPalette {
  AppPalette._();
  static const seed = Color(0xFF256D52);
  static const deep = Color(0xFF22392F);
  static const gold = Color(0xFFF2C46D);
  static const lunch = Color(0xFF2F8F6B);
  static const dinner = Color(0xFF256D52);

  static const heroGradient = LinearGradient(
    colors: [Color(0xFF2F8F6B), Color(0xFF1F5A44)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const _avatars = [
    Color(0xFF5B5BD6),
    Color(0xFF00B8A9),
    Color(0xFFFF6B6B),
    Color(0xFFFFA62B),
    Color(0xFF8E44AD),
    Color(0xFF2D9CDB),
    Color(0xFFEB5E8C),
    Color(0xFF27AE60),
  ];

  /// একই uid সবসময় একই রঙ পায়।
  static Color avatar(String key) {
    final h = key.codeUnits.fold<int>(0, (a, b) => (a * 31 + b) & 0x7fffffff);
    return _avatars[h % _avatars.length];
  }
}
