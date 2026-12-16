import '../../../../common/platform/export_result.dart';
import 'php_package.dart';

/// Избранное. Хранится на устройстве и открывается без сети.
abstract interface class IFavoritesRepository {
  Future<List<PhpPackage>> getAll();

  /// Сохраняет избранное целиком: хранилище «ключ → строка» пишет всё сразу.
  Future<void> saveAll(List<PhpPackage> items);

  /// Отдаёт избранное файлом. Что получилось, зависит от платформы.
  Future<ExportResult> export(List<PhpPackage> items);
}
