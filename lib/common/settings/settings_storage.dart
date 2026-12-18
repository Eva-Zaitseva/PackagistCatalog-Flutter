import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Настройки приложения, которые переживают перезапуск: тема и язык.
///
/// Обёртка над `shared_preferences`: ключи и формат значений знает только этот
/// класс. Cubit темы и языка получают его в конструкторе и про
/// `shared_preferences` не знают.
///
/// Хранилище читается один раз в `main`, до первого кадра. Дальше чтение
/// синхронное, из памяти, поэтому тема не мигает при запуске.
class SettingsStorage {
  SettingsStorage(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _themeModeKey = 'theme_mode';
  static const String _localeKey = 'locale';

  /// Все ключи настроек. `SharedPreferencesWithCache` читает при старте только
  /// их.
  static const Set<String> keys = {_themeModeKey, _localeKey};

  /// Создаётся в `main` до `runApp`: чтение с диска асинхронное.
  static Future<SettingsStorage> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: keys),
    );
    return SettingsStorage(prefs);
  }

  /// Сохранённая тема. Ничего не сохранено или сохранено то, чего мы не
  /// знаем: системная.
  ThemeMode get themeMode => switch (_prefs.getString(_themeModeKey)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeModeKey, mode.name);

  /// Сохранённый язык. `null` — следовать языку системы.
  Locale? get locale => switch (_prefs.getString(_localeKey)) {
        'ru' => const Locale('ru'),
        'en' => const Locale('en'),
        _ => null,
      };

  Future<void> setLocale(Locale? locale) =>
      _prefs.setString(_localeKey, locale?.languageCode ?? 'system');
}
