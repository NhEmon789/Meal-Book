import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  SettingsState copyWith({
    Locale? locale,
    bool? banglaDigits,
    ThemeMode? themeMode,
  }) => SettingsState(
    locale: locale ?? this.locale,
    banglaDigits: banglaDigits ?? this.banglaDigits,
    themeMode: themeMode ?? this.themeMode,
  );
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() => const SettingsState();

  void setLocale(Locale l) => state = state.copyWith(locale: l);
  void setBanglaDigits(bool v) => state = state.copyWith(banglaDigits: v);
  void setThemeMode(ThemeMode m) => state = state.copyWith(themeMode: m);
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

final formatProvider = Provider<AppFormat>((ref) {
  final s = ref.watch(settingsProvider);
  return AppFormat(
    languageCode: s.locale.languageCode,
    banglaDigits: s.banglaDigits,
  );
});
