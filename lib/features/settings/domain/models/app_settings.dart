import 'package:flutter/material.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('ar'),
    this.isDataSaverEnabled = false,
  });

  final ThemeMode themeMode;
  final Locale locale;
  final bool isDataSaverEnabled;

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool? isDataSaverEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      isDataSaverEnabled: isDataSaverEnabled ?? this.isDataSaverEnabled,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          runtimeType == other.runtimeType &&
          themeMode == other.themeMode &&
          locale == other.locale &&
          isDataSaverEnabled == other.isDataSaverEnabled;

  @override
  int get hashCode => Object.hash(themeMode, locale, isDataSaverEnabled);
}
