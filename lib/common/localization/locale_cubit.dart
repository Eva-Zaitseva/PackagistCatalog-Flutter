import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../settings/settings_storage.dart';

/// Язык интерфейса всего приложения.
class LocaleState {
  const LocaleState(this.locale);

  /// `null` — использовать язык системы.
  final Locale? locale;
}

/// Переключает язык подписей интерфейса (ru/en).
///
/// Данные каталога не переводятся. Начальное значение берётся из хранилища,
/// каждое переключение туда записывается.
class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._settings) : super(LocaleState(_settings.locale));

  final SettingsStorage _settings;

  void setSystem() {
    emit(const LocaleState(null));
    _settings.setLocale(null);
  }

  void setRussian() {
    emit(const LocaleState(Locale('ru')));
    _settings.setLocale(const Locale('ru'));
  }

  void setEnglish() {
    emit(const LocaleState(Locale('en')));
    _settings.setLocale(const Locale('en'));
  }
}
