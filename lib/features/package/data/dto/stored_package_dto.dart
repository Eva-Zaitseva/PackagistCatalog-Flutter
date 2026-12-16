import 'package:json_annotation/json_annotation.dart';

part 'stored_package_dto.g.dart';

/// Запись в том виде, в каком она лежит в локальном хранилище.
///
/// Это не ответ сервера, а наш собственный формат: в нём ровно поля модели.
/// Сервер может поменять ответ, а сохранённое у пользователя останется
/// читаемым.
///
/// Запись хранится целиком, а не только имя: без сети приложение должно
/// показать название, описание и счётчики, а взять их больше неоткуда.
@JsonSerializable(createToJson: true, explicitToJson: true)
class StoredPackageDto {
  const StoredPackageDto({
    required this.name,
    required this.description,
    required this.version,
    required this.downloads,
    required this.stars,
    required this.require,
  });

  factory StoredPackageDto.fromJson(Map<String, dynamic> json) =>
      _$StoredPackageDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoredPackageDtoToJson(this);

  final String name;
  final String description;
  final String version;
  final int downloads;
  final int stars;

  /// Зависимости пакета: имя → ограничение версии.
  final Map<String, String> require;
}
