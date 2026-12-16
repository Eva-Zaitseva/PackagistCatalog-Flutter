import 'dart:convert';

import '../../../../common/platform/file_export.dart';
import '../domain/i_favorites_repository.dart';
import '../domain/php_package.dart';
import 'data_sources/i_local_package_data_source.dart';
import 'mappers/stored_package_mapper.dart';

/// Избранное в локальном хранилище. Сети здесь нет вообще.
final class FavoritesRepository implements IFavoritesRepository {
  const FavoritesRepository(this._local);

  final ILocalPackageDataSource _local;

  @override
  Future<List<PhpPackage>> getAll() async => [
        for (final item in await _local.getFavorites()) item.toModel(),
      ];

  @override
  Future<void> saveAll(List<PhpPackage> items) =>
      _local.saveFavorites([for (final item in items) item.toStored()]);

  /// JSON: имя, описание, версия, загрузки, звёзды и зависимости. Данные как
  /// в API, без перевода: файл читают другие программы, а не интерфейс.
  @override
  Future<ExportResult> export(List<PhpPackage> items) {
    final data = [
      for (final item in items)
        {
          'name': item.name,
          'description': item.description,
          'version': item.version,
          'downloads': item.downloads,
          'stars': item.stars,
          'require': item.require,
        },
    ];
    final content = const JsonEncoder.withIndent('  ').convert(data);
    return exportTextFile(_fileName, '$content\n');
  }

  static const String _fileName = 'packagist_favorites.json';
}
