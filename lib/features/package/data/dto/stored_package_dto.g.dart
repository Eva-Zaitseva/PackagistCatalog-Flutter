// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_package_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredPackageDto _$StoredPackageDtoFromJson(Map<String, dynamic> json) =>
    StoredPackageDto(
      name: json['name'] as String,
      description: json['description'] as String,
      version: json['version'] as String,
      downloads: (json['downloads'] as num).toInt(),
      stars: (json['stars'] as num).toInt(),
      require: Map<String, String>.from(json['require'] as Map),
    );

Map<String, dynamic> _$StoredPackageDtoToJson(StoredPackageDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
      'version': instance.version,
      'downloads': instance.downloads,
      'stars': instance.stars,
      'require': instance.require,
    };
