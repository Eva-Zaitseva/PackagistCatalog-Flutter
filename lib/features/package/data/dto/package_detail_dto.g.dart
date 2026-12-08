// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_detail_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageDetailResponseDto _$PackageDetailResponseDtoFromJson(
  Map<String, dynamic> json,
) => PackageDetailResponseDto(
  package: PackageDetailDto.fromJson(json['package'] as Map<String, dynamic>),
);

PackageDetailDto _$PackageDetailDtoFromJson(Map<String, dynamic> json) =>
    PackageDetailDto(
      downloads: (_readDownloadsTotal(json, 'downloads') as num?)?.toInt() ?? 0,
      favers: (json['favers'] as num?)?.toInt() ?? 0,
      versions:
          (json['versions'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              k,
              PackageVersionDto.fromJson(e as Map<String, dynamic>),
            ),
          ) ??
          const {},
    );

PackageVersionDto _$PackageVersionDtoFromJson(Map<String, dynamic> json) =>
    PackageVersionDto(
      version: json['version'] as String?,
      description: json['description'] as String?,
      require: (json['require'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ),
    );
