import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../settings/settings_storage.dart';

/// Режим темы всего приложения.
class ThemeState {
  const ThemeState(this.mode);

  /// `system` — следовать за системной темой.
  final ThemeMode mode;
}

/// Переключает светлую/тёмную/системную тему.
///
/// Начальное значение берётся из хранилища, каждое переключение туда
/// записывается.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._settings) : super(ThemeState(_settings.themeMode));

  final SettingsStorage _settings;

  void set(ThemeMode mode) {
    emit(ThemeState(mode));
    _settings.setThemeMode(mode);
  }
}
