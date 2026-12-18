import '../../domain/php_package.dart';
import '../dto/stored_package_dto.dart';

/// Модель → формат хранилища. Нужен при записи.
extension PhpPackageStoredMapper on PhpPackage {
  StoredPackageDto toStored() => StoredPackageDto(
        name: name,
        description: description,
        version: version,
        downloads: downloads,
        stars: stars,
        require: require,
      );
}

/// Формат хранилища → модель. Нужен при чтении.
extension StoredPackageDtoMapper on StoredPackageDto {
  PhpPackage toModel() => PhpPackage(
        name: name,
        description: description,
        version: version,
        downloads: downloads,
        stars: stars,
        require: require,
      );
}
