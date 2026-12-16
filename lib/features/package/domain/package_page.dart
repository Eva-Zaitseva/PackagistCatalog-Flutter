import 'php_package.dart';

/// Одна страница выдачи поиска.
class PackagePage {
  const PackagePage({
    required this.packages,
    required this.total,
    required this.hasMore,
    this.fromCache = false,
  });

  final List<PhpPackage> packages;

  /// Сколько всего пакетов найдено по запросу.
  final int total;

  /// Есть ли следующая страница выдачи.
  final bool hasMore;

  /// Страница прочитана из локального хранилища, потому что сети не было.
  /// Над списком плашка «показаны сохранённые данные».
  final bool fromCache;
}
