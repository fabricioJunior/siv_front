// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'referencia_midia_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReferenciaMidiaDto _$ReferenciaMidiaDtoFromJson(Map<String, dynamic> json) =>
    ReferenciaMidiaDto(
      id: (json['id'] as num).toInt(),
      url: json['url'] as String,
      urlMiniatura: json['urlMiniatura'] as String?,
      isDefault: json['isDefault'] as bool,
      isPublic: json['isPublic'] as bool,
      referenciaId: (json['referenciaId'] as num).toInt(),
      descricao: json['description'] as String?,
      tamanho: json['tamanho'] as String?,
      cor: json['cor'] as String?,
      estampa: json['estampa'] as String?,
      origem: json['origem'] as String? ?? 'site',
    );

Map<String, dynamic> _$ReferenciaMidiaDtoToJson(ReferenciaMidiaDto instance) =>
    <String, dynamic>{
      'url': instance.url,
      'isDefault': instance.isDefault,
      'isPublic': instance.isPublic,
      'referenciaId': instance.referenciaId,
      'urlMiniatura': instance.urlMiniatura,
      'description': instance.descricao,
      'cor': instance.cor,
      'tamanho': instance.tamanho,
      'estampa': instance.estampa,
    };
