import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/stored_package_dto.dart';
import 'i_local_package_data_source.dart';

/// Локальные данные в `shared_preferences`.
///
/// Хранилище «ключ → строка», поэтому список записей лежит под одним ключом
/// одной JSON-строкой: читаем целиком и пишем целиком. В браузере это
/// localStorage, его видно в F12 → Application → Local Storage.
final class LocalPackageDataSource implements ILocalPackageDataSource {
  LocalPackageDataSource(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const String _favoritesKey = 'favorites';
  static const String _detailsKey = 'details';

  static String _pageKey(int page) => 'page_$page';

  @override
  Future<StoredPackagePage?> getPage(int page) async {
    final json = await _prefs.getString(_pageKey(page));
    if (json == null) return null;
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      final items = [
        for (final item in map['items'] as List<dynamic>)
          StoredPackageDto.fromJson(item as Map<String, dynamic>),
      ];
      return StoredPackagePage(
        items: items,
        total: map['total'] as int,
        hasMore: map['hasMore'] as bool,
      );
    } on Object {
      // Старая версия приложения могла записать другой формат. Такой кэш
      // считаем пустым, а не падаем при запуске.
      return null;
    }
  }

  @override
  Future<void> savePage({
    required int page,
    required List<StoredPackageDto> items,
    required int total,
    required bool hasMore,
  }) =>
      _prefs.setString(
        _pageKey(page),
        jsonEncode({
          'total': total,
          'hasMore': hasMore,
          'items': [for (final item in items) item.toJson()],
        }),
      );

  @override
  Future<StoredPackageDto?> getDetail(String name) async {
    final details = await _readDetails();
    final json = details[name];
    if (json == null) return null;
    try {
      return StoredPackageDto.fromJson(json as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> saveDetail(StoredPackageDto item) async {
    final details = await _readDetails();
    details[item.name] = item.toJson();
    await _prefs.setString(_detailsKey, jsonEncode(details));
  }

  @override
  Future<List<StoredPackageDto>> getFavorites() async =>
      await _readList(_favoritesKey) ?? [];

  @override
  Future<void> saveFavorites(List<StoredPackageDto> items) =>
      _writeList(_favoritesKey, items);

  Future<Map<String, dynamic>> _readDetails() async {
    final json = await _prefs.getString(_detailsKey);
    if (json == null) return {};
    try {
      return jsonDecode(json) as Map<String, dynamic>;
    } on Object {
      return {};
    }
  }

  Future<List<StoredPackageDto>?> _readList(String key) async {
    final json = await _prefs.getString(key);
    if (json == null) return null;
    try {
      final list = jsonDecode(json) as List<dynamic>;
      return [
        for (final item in list)
          StoredPackageDto.fromJson(item as Map<String, dynamic>),
      ];
    } on Object {
      return null;
    }
  }

  Future<void> _writeList(String key, List<StoredPackageDto> items) =>
      _prefs.setString(key, jsonEncode([for (final item in items) item.toJson()]));
}
