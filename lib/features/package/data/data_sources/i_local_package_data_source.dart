import '../dto/stored_package_dto.dart';

/// Сохранённая страница каталога: записи и счётчики из ответа поиска.
class StoredPackagePage {
  const StoredPackagePage({
    required this.items,
    required this.total,
    required this.hasMore,
  });

  final List<StoredPackageDto> items;

  /// Сколько всего пакетов нашлось по запросу.
  final int total;

  /// Была ли у выдачи следующая страница.
  final bool hasMore;
}

/// Что приложение хранит у себя на диске: страницы каталога, детали и
/// избранное.
///
/// Рядом с сетевым датасорсом. Репозиторий решает, откуда брать данные:
/// сеть есть — из сети, и сразу сохраняет сюда; сети нет — отсюда.
abstract interface class ILocalPackageDataSource {
  /// Сохранённая страница каталога. Ничего не сохранено или сохранённое не
  /// читается: null.
  Future<StoredPackagePage?> getPage(int page);

  Future<void> savePage({
    required int page,
    required List<StoredPackageDto> items,
    required int total,
    required bool hasMore,
  });

  /// Сохранённая деталь пакета по имени или `null`.
  Future<StoredPackageDto?> getDetail(String name);

  Future<void> saveDetail(StoredPackageDto item);

  Future<List<StoredPackageDto>> getFavorites();

  Future<void> saveFavorites(List<StoredPackageDto> items);
}
