import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../format/app_format.dart';

class SettingsState {
  const SettingsState({
    this.locale = const Locale('bn'),
    this.banglaDigits = true,
    this.themeMode = ThemeMode.system,
  });
  final Locale locale;
  final bool banglaDigits;
  final ThemeMode themeMode;

  SettingsState copyWith({Locale? locale, bool? banglaDigits, ThemeMode? themeMode}) =>
      SettingsState(
        locale: locale ?? this.locale,
        banglaDigits: banglaDigits ?? this.banglaDigits,
        themeMode: themeMode ?? this.themeMode,
      );
}

/// main() এ আসল মান দিয়ে override করা হয়। টেস্টে null থাকে, তাই কিছু সংরক্ষণ হয় না।
final sharedPrefsProvider = Provider<SharedPreferences?>((ref) => null);

class SettingsNotifier extends Notifier<SettingsState> {
  static const _kLang = 'settings.lang';
  static const _kDigits = 'settings.bnDigits';
  static const _kTheme = 'settings.theme';

  SharedPreferences? get _prefs => ref.read(sharedPrefsProvider);

  @override
  SettingsState build() {
    final p = ref.read(sharedPrefsProvider);
    if (p == null) return const SettingsState();
    final theme = p.getString(_kTheme);
    return SettingsState(
      locale: Locale(p.getString(_kLang) == 'en' ? 'en' : 'bn'),
      banglaDigits: p.getBool(_kDigits) ?? true,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => ThemeMode.system,
      ),
    );
  }

  void setLocale(Locale l) {
    state = state.copyWith(locale: l);
    _prefs?.setString(_kLang, l.languageCode);
  }

  void setBanglaDigits(bool v) {
    state = state.copyWith(banglaDigits: v);
    _prefs?.setBool(_kDigits, v);
  }

  void setThemeMode(ThemeMode m) {
    state = state.copyWith(themeMode: m);
    _prefs?.setString(_kTheme, m.name);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);

final formatProvider = Provider<AppFormat>((ref) {
  final s = ref.watch(settingsProvider);
  return AppFormat(languageCode: s.locale.languageCode, banglaDigits: s.banglaDigits);
});