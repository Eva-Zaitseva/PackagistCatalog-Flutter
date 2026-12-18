import '../../domain/php_package.dart';
import '../dto/package_detail_dto.dart';
import '../dto/package_search_dto.dart';

/// Перевод DTO в доменную модель.
///
/// Единственное место, которое правят, если изменится форма ответа API.
extension PackageSummaryDtoMapper on PackageSummaryDto {
  PhpPackage toModel() => PhpPackage(
        name: name,
        description: description,
        // В краткой выдаче поиска версии нет.
        version: '',
        downloads: downloads,
        stars: favers,
      );
}

extension PackageDetailResponseDtoMapper on PackageDetailResponseDto {
  /// Полные данные пакета: берём последнюю стабильную версию.
  ///
  /// Версии приходят от последней к ранней, но первой может стоять
  /// пререлиз (например `v8.2.0-BETA2`) — тогда берём первый релиз.
  PhpPackage toModel(String name) {
    final versionsList = package.versions.values.toList();

    // Ответ может быть minified (`composer/2.0`): в старых версиях
    // опущены поля, совпадающие с более новой версией. Разворачиваем
    // наследование: absent-поля достаются от соседа сверху (он новее).
    final versions = <PackageVersionDto>[];
    var carry = const PackageVersionDto();
    for (final version in versionsList) {
      carry = PackageVersionDto(
        version: version.version ?? carry.version,
        description: version.description ?? carry.description,
        require: version.require ?? carry.require,
      );
      versions.add(carry);
    }

    var latest = versions.isNotEmpty ? versions.first : const PackageVersionDto();
    for (final version in versions) {
      if (_isStable(version.version)) {
        latest = version;
        break;
      }
    }

    return PhpPackage(
      name: name,
      description: latest.description ?? '',
      version: latest.version ?? '',
      downloads: package.downloads,
      stars: package.favers,
      require: latest.require ?? const {},
    );
  }
}

/// Стабильная версия: не пререлиз (`-BETA2`) и не `dev`-ветка.
bool _isStable(String? version) {
  if (version == null) return false;
  return !version.contains('-') && !version.contains('dev');
}
