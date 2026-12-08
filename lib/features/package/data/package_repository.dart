import '../../../../common/network/load_exception.dart';
import '../domain/i_package_repository.dart';
import '../domain/package_page.dart';
import '../domain/php_package.dart';
import 'data_sources/i_package_data_source.dart';
import 'dto/package_detail_dto.dart';
import 'mappers/package_mapper.dart';

/// Каталог PHP-пакетов из сети Packagist.
class PackageRepository implements IPackageRepository {
  const PackageRepository(this._dataSource);

  final IPackageDataSource _dataSource;

  /// Packagist не отдаёт каталог без поискового запроса
  /// (400 «Missing search query»), поэтому пустой запрос заменяем
  /// на широкий: почти все пакеты упоминают PHP.
  static const _defaultQuery = 'php';

  @override
  Future<PackagePage> search(String query, {int page = 1}) async {
    final trimmed = query.trim();
    final effective = trimmed.isEmpty ? _defaultQuery : trimmed;

    final dto = await _dataSource.search(effective, page: page);
    return PackagePage(
      packages: [for (final item in dto.results) item.toModel()],
      total: dto.total,
      hasMore: dto.next != null,
    );
  }

  @override
  Future<PhpPackage?> getByName(String name) async {
    // Ответ детали содержит и версии с require, и счётчики
    // (загрузки, звёзды), поэтому второй запрос не нужен.
    final PackageDetailResponseDto? dto = await _loadDetail(name);
    if (dto == null) return null;

    return dto.toModel(name);
  }

  @override
  Future<bool> exists(String name) async {
    final dto = await _dataSource.search(name);
    return dto.results.any((item) => item.name == name);
  }

  /// Метаданные пакета; `null`, если пакета нет (404).
  Future<PackageDetailResponseDto?> _loadDetail(String name) async {
    try {
      final PackageDetailResponseDto dto =
          await _dataSource.getPackage(name);
      return dto;
    } on LoadClientException catch (exception) {
      // 404 — это «пакета нет», а не ошибка загрузки.
      if (exception.statusCode == 404) return null;
      rethrow;
    }
  }
}
