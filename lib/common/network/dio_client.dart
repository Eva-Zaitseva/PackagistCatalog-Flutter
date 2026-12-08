import 'package:dio/dio.dart';

/// Адрес API Packagist.
///
/// Единственное место в приложении, где он задан: и поиск, и метаданные
/// пакета живут на `packagist.org`, поэтому менять адрес нужно только здесь.
abstract final class PackagistHosts {
  /// Каталог и метаданные: `https://packagist.org`.
  ///
  /// Деталь берётся из `/packages/{name}.json`, а не из `repo.packagist.org`:
  /// только `packagist.org` отдаёт `Access-Control-Allow-Origin`, поэтому
  /// в браузере работают и список, и деталь без флага `--disable-web-security`.
  static const base = 'https://packagist.org';
}

/// Debug-режим без зависимости от flutter/foundation: тот же признак,
/// по которому Flutter отличает release (в debug `dart.vm.product` = false).
/// Так dio_client можно использовать и вне Flutter, например в probe-скриптах.
const bool _kDebugLog = !bool.fromEnvironment('dart.vm.product');

/// Создаёт настроенный Dio.
///
/// Вызывается один раз в корне приложения; дальше Dio передаётся
/// API-клиенту через конструктор.
Dio createDio() {
  final dio = Dio();
  dio.options
    ..connectTimeout = const Duration(seconds: 15)
    ..receiveTimeout = const Duration(seconds: 30)
    // Packagist просит указывать контакт в User-Agent.
    ..headers['User-Agent'] = 'PackagistCatalog-Lab/1.0 (flutter study app)';

  if (_kDebugLog) {
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
      ),
    );
  }
  return dio;
}
