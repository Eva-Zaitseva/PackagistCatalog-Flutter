import '../../../../common/network/load_exception.dart';
import '../domain/i_package_repository.dart';
import '../domain/package_page.dart';
import '../domain/php_package.dart';
import 'data_sources/i_local_package_data_source.dart';
import 'data_sources/i_package_data_source.dart';
import 'dto/package_detail_dto.dart';
import 'mappers/package_mapper.dart';
import 'mappers/stored_package_mapper.dart';

/// Каталог PHP-пакетов и репозиторий на двух датасорсах: сетевом и локальном.
///
/// Репозиторий берёт DTO у датасорсов и отдаёт наверх только модели
/// приложения. Где взять данные, решает он: Cubit про кэш не знает, он видит
/// только флаг [PackagePage.fromCache].
class PackageRepository implements IPackageRepository {
  const PackageRepository(this._network, this._local);

  final IPackageDataSource _network;
  final ILocalPackageDataSource _local;

  /// Packagist не отдаёт каталог без поискового запроса
  /// (400 «Missing search query»), поэтому пустой запрос заменяем
  /// на широкий: почти все пакеты упоминают PHP.
  static const _defaultQuery = 'php';

  @override
  Future<PackagePage> search(String query, {int page = 1}) async {
    final trimmed = query.trim();
    final isCatalog = trimmed.isEmpty;
    final effective = isCatalog ? _defaultQuery : trimmed;

    try {
      final dto = await _network.search(effective, page: page);
      final packages = [for (final item in dto.results) item.toModel()];
      final result = PackagePage(
        packages: packages,
        total: dto.total,
        hasMore: dto.next != null,
      );
      // Сеть ответила: каждую успешную страницу сохраняем сразу, а не в конце
      // списка. До конца списка можно и не долистать.
      if (isCatalog) {
        await _local.savePage(
          page: page,
          items: [for (final item in packages) item.toStored()],
          total: dto.total,
          hasMore: result.hasMore,
        );
      }
      return result;
    } on LoadException catch (exception) {
      // Кэш нужен, только когда сеть не ответила. Ошибку сервера и 404 им не
      // прикрываем: сервер ответил, и ответ надо показать.
      if (exception is! LoadNetworkException &&
          exception is! LoadTimeoutException) {
        rethrow;
      }
      if (!isCatalog) rethrow;
      final cached = await _local.getPage(page);
      // Сохранённого нет: экран покажет ту же ошибку, что и без кэша.
      if (cached == null) rethrow;
      return PackagePage(
        packages: [for (final item in cached.items) item.toModel()],
        total: cached.total,
        hasMore: cached.hasMore,
        fromCache: true,
      );
    }
  }

  @override
  Future<PhpPackage?> getByName(String name) async {
    try {
      // Ответ детали содержит и версии с require, и счётчики
      // (загрузки, звёзды), поэтому второй запрос не нужен.
      final PackageDetailResponseDto? dto = await _loadDetail(name);
      if (dto == null) return null;
      final package = dto.toModel(name);
      await _local.saveDetail(package.toStored());
      return package;
    } on LoadException catch (exception) {
      if (exception is! LoadNetworkException &&
          exception is! LoadTimeoutException) {
        rethrow;
      }
      // Без сети открываем уже загруженный пакет из сохранённого.
      final stored = await _local.getDetail(name);
      if (stored == null) rethrow;
      return stored.toModel();
    }
  }

  @override
  Future<bool> exists(String name) async {
    final dto = await _network.search(name);
    return dto.results.any((item) => item.name == name);
  }

  /// Метаданные пакета; `null`, если пакета нет (404).
  Future<PackageDetailResponseDto?> _loadDetail(String name) async {
    try {
      final PackageDetailResponseDto dto = await _network.getPackage(name);
      return dto;
    } on LoadClientException catch (exception) {
      // 404 — это «пакета нет», а не ошибка загрузки.
      if (exception.statusCode == 404) return null;
      rethrow;
    }
  }
}
