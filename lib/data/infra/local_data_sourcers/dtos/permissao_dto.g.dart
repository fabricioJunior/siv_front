// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permissao_dto.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetPermissaoDtoCollection on Isar {
  IsarCollection<PermissaoDto> get permissaoDtos => this.collection();
}

const PermissaoDtoSchema = CollectionSchema(
  name: r'PermissaoDto',
  id: 101743438866494632,
  properties: {
    r'descontinuado': PropertySchema(
      id: 0,
      name: r'descontinuado',
      type: IsarType.bool,
    ),
    r'hashCode': PropertySchema(id: 1, name: r'hashCode', type: IsarType.long),
    r'id': PropertySchema(id: 2, name: r'id', type: IsarType.string),
    r'nome': PropertySchema(id: 3, name: r'nome', type: IsarType.string),
    r'nomeAmigavel': PropertySchema(
      id: 4,
      name: r'nomeAmigavel',
      type: IsarType.string,
    ),
    r'stringify': PropertySchema(
      id: 5,
      name: r'stringify',
      type: IsarType.bool,
    ),
  },

  estimateSize: _permissaoDtoEstimateSize,
  serialize: _permissaoDtoSerialize,
  deserialize: _permissaoDtoDeserialize,
  deserializeProp: _permissaoDtoDeserializeProp,
  idName: r'dataBaseId',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _permissaoDtoGetId,
  getLinks: _permissaoDtoGetLinks,
  attach: _permissaoDtoAttach,
  version: '3.4.1',
);

int _permissaoDtoEstimateSize(
  PermissaoDto object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.id.length * 3;
  {
    final value = object.nome;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.nomeAmigavel;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _permissaoDtoSerialize(
  PermissaoDto object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.descontinuado);
  writer.writeLong(offsets[1], object.hashCode);
  writer.writeString(offsets[2], object.id);
  writer.writeString(offsets[3], object.nome);
  writer.writeString(offsets[4], object.nomeAmigavel);
  writer.writeBool(offsets[5], object.stringify);
}

PermissaoDto _permissaoDtoDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PermissaoDto(
    descontinuado: reader.readBool(offsets[0]),
    id: reader.readString(offsets[2]),
    nome: reader.readStringOrNull(offsets[3]),
    nomeAmigavel: reader.readStringOrNull(offsets[4]),
  );
  return object;
}

P _permissaoDtoDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readBoolOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _permissaoDtoGetId(PermissaoDto object) {
  return object.dataBaseId;
}

List<IsarLinkBase<dynamic>> _permissaoDtoGetLinks(PermissaoDto object) {
  return [];
}

void _permissaoDtoAttach(
  IsarCollection<dynamic> col,
  Id id,
  PermissaoDto object,
) {}

extension PermissaoDtoQueryWhereSort
    on QueryBuilder<PermissaoDto, PermissaoDto, QWhere> {
  QueryBuilder<PermissaoDto, PermissaoDto, QAfterWhere> anyDataBaseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PermissaoDtoQueryWhere
    on QueryBuilder<PermissaoDto, PermissaoDto, QWhereClause> {
  QueryBuilder<PermissaoDto, PermissaoDto, QAfterWhereClause> dataBaseIdEqualTo(
    Id dataBaseId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: dataBaseId, upper: dataBaseId),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterWhereClause>
  dataBaseIdNotEqualTo(Id dataBaseId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: dataBaseId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: dataBaseId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: dataBaseId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: dataBaseId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterWhereClause>
  dataBaseIdGreaterThan(Id dataBaseId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: dataBaseId, includeLower: include),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterWhereClause>
  dataBaseIdLessThan(Id dataBaseId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: dataBaseId, includeUpper: include),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterWhereClause> dataBaseIdBetween(
    Id lowerDataBaseId,
    Id upperDataBaseId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerDataBaseId,
          includeLower: includeLower,
          upper: upperDataBaseId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension PermissaoDtoQueryFilter
    on QueryBuilder<PermissaoDto, PermissaoDto, QFilterCondition> {
  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  dataBaseIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'dataBaseId', value: value),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  dataBaseIdGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'dataBaseId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  dataBaseIdLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'dataBaseId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  dataBaseIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'dataBaseId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  descontinuadoEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'descontinuado', value: value),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  hashCodeEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hashCode', value: value),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  hashCodeGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'hashCode',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  hashCodeLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'hashCode',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  hashCodeBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'hashCode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> idEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> idGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> idLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> idBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> idStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> idEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> idContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> idMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'id',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> idIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: ''),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  idIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'id', value: ''),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> nomeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'nome'),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'nome'),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> nomeEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'nome',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'nome',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> nomeLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'nome',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> nomeBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'nome',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'nome',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> nomeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'nome',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> nomeContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'nome',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition> nomeMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'nome',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nome', value: ''),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nome', value: ''),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'nomeAmigavel'),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'nomeAmigavel'),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'nomeAmigavel',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'nomeAmigavel',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'nomeAmigavel',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'nomeAmigavel',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'nomeAmigavel',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'nomeAmigavel',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'nomeAmigavel',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'nomeAmigavel',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nomeAmigavel', value: ''),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  nomeAmigavelIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nomeAmigavel', value: ''),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  stringifyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'stringify'),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  stringifyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'stringify'),
      );
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterFilterCondition>
  stringifyEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'stringify', value: value),
      );
    });
  }
}

extension PermissaoDtoQueryObject
    on QueryBuilder<PermissaoDto, PermissaoDto, QFilterCondition> {}

extension PermissaoDtoQueryLinks
    on QueryBuilder<PermissaoDto, PermissaoDto, QFilterCondition> {}

extension PermissaoDtoQuerySortBy
    on QueryBuilder<PermissaoDto, PermissaoDto, QSortBy> {
  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> sortByDescontinuado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descontinuado', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy>
  sortByDescontinuadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descontinuado', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> sortByHashCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hashCode', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> sortByHashCodeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hashCode', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> sortByNome() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nome', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> sortByNomeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nome', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> sortByNomeAmigavel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nomeAmigavel', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy>
  sortByNomeAmigavelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nomeAmigavel', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> sortByStringify() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stringify', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> sortByStringifyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stringify', Sort.desc);
    });
  }
}

extension PermissaoDtoQuerySortThenBy
    on QueryBuilder<PermissaoDto, PermissaoDto, QSortThenBy> {
  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenByDataBaseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataBaseId', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy>
  thenByDataBaseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataBaseId', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenByDescontinuado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descontinuado', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy>
  thenByDescontinuadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descontinuado', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenByHashCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hashCode', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenByHashCodeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hashCode', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenByNome() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nome', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenByNomeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nome', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenByNomeAmigavel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nomeAmigavel', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy>
  thenByNomeAmigavelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nomeAmigavel', Sort.desc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenByStringify() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stringify', Sort.asc);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QAfterSortBy> thenByStringifyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stringify', Sort.desc);
    });
  }
}

extension PermissaoDtoQueryWhereDistinct
    on QueryBuilder<PermissaoDto, PermissaoDto, QDistinct> {
  QueryBuilder<PermissaoDto, PermissaoDto, QDistinct>
  distinctByDescontinuado() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'descontinuado');
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QDistinct> distinctByHashCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hashCode');
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QDistinct> distinctById({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'id', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QDistinct> distinctByNome({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nome', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QDistinct> distinctByNomeAmigavel({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nomeAmigavel', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PermissaoDto, PermissaoDto, QDistinct> distinctByStringify() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stringify');
    });
  }
}

extension PermissaoDtoQueryProperty
    on QueryBuilder<PermissaoDto, PermissaoDto, QQueryProperty> {
  QueryBuilder<PermissaoDto, int, QQueryOperations> dataBaseIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dataBaseId');
    });
  }

  QueryBuilder<PermissaoDto, bool, QQueryOperations> descontinuadoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'descontinuado');
    });
  }

  QueryBuilder<PermissaoDto, int, QQueryOperations> hashCodeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hashCode');
    });
  }

  QueryBuilder<PermissaoDto, String, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PermissaoDto, String?, QQueryOperations> nomeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nome');
    });
  }

  QueryBuilder<PermissaoDto, String?, QQueryOperations> nomeAmigavelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nomeAmigavel');
    });
  }

  QueryBuilder<PermissaoDto, bool?, QQueryOperations> stringifyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stringify');
    });
  }
}
