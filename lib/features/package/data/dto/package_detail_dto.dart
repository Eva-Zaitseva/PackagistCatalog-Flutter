import 'package:json_annotation/json_annotation.dart';

part 'package_detail_dto.g.dart';

/// Ответ `packages/{name}.json`: данные пакета и все его версии.
@JsonSerializable(createToJson: false)
class PackageDetailResponseDto {
  const PackageDetailResponseDto({required this.package});

  factory PackageDetailResponseDto.fromJson(Map<String, dynamic> json) =>
      _$PackageDetailResponseDtoFromJson(json);

  @JsonKey(name: 'package')
  final PackageDetailDto package;
}

/// Пакет целиком: счётчики и версии.
@JsonSerializable(createToJson: false)
class PackageDetailDto {
  const PackageDetailDto({
    this.downloads = 0,
    this.favers = 0,
    this.versions = const {},
  });

  factory PackageDetailDto.fromJson(Map<String, dynamic> json) =>
      _$PackageDetailDtoFromJson(json);

  /// Загрузки за всё время. В ответе это объект `{total, monthly, daily}`,
  /// наверх нужно только общее число.
  @JsonKey(readValue: _readDownloadsTotal)
  final int downloads;

  /// «Звёзды» пакета на GitHub.
  final int favers;

  /// Версии пакета: ключ — строка версии, значение — её данные.
  final Map<String, PackageVersionDto> versions;
}

/// Достаёт `downloads.total` из ответа.
int _readDownloadsTotal(Map<dynamic, dynamic> json, String key) {
  final value = json['downloads'];
  if (value is Map) return (value['total'] as num?)?.toInt() ?? 0;
  if (value is num) return value.toInt();
  return 0;
}

/// Одна версия пакета.
@JsonSerializable(createToJson: false)
class PackageVersionDto {
  const PackageVersionDto({
    this.version,
    this.description,
    this.require,
  });

  factory PackageVersionDto.fromJson(Map<String, dynamic> json) =>
      _$PackageVersionDtoFromJson(json);

  /// Строка версии, например `v8.2.0-BETA2`.
  final String? version;

  final String? description;

  /// Зависимости этой версии: имя → ограничение.
  final Map<String, String>? require;
}
