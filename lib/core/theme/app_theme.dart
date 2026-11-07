import 'package:flutter/material.dart';

@immutable
class MoneyColors extends ThemeExtension<MoneyColors> {
  const MoneyColors({required this.gain, required this.owe});
  final Color gain; // পাবেন
  final Color owe; // দিতে হবে

  @override
  MoneyColors copyWith({Color? gain, Color? owe}) =>
      MoneyColors(gain: gain ?? this.gain, owe: owe ?? this.owe);

  @override
  MoneyColors lerp(ThemeExtension<MoneyColors>? other, double t) {
    if (other is! MoneyColors) return this;
    return MoneyColors(
      gain: Color.lerp(gain, other.gain, t)!,
      owe: Color.lerp(owe, other.owe, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static const _seed = Color(0xFF2E7D32);
  static const fontFamily = 'NotoSansBengali';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: b);
    final isLight = b == Brightness.light;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: const AppBarTheme(centerTitle: false),
      navigationBarTheme: const NavigationBarThemeData(height: 68),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 52)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(64, 52)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      extensions: [
        MoneyColors(
          gain: isLight ? const Color(0xFF1B7F3A) : const Color(0xFF6FD98A),
          owe: isLight ? const Color(0xFFC62828) : const Color(0xFFFF8A80),
        ),
      ],
    );
  }
}
