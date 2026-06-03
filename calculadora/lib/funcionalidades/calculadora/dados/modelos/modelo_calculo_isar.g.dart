// GENERATED CODE - DO NOT MODIFY BY HAND
// Gerado manualmente baseado no formato Isar 3.1.x

// ignore_for_file: type=lint

part of 'modelo_calculo_isar.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, typedef_legacy_in_declaration, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetModeloCalculoIsarCollection on Isar {
  IsarCollection<ModeloCalculoIsar> get modeloCalculoIsars =>
      this.collection();
}

const ModeloCalculoIsarSchema = CollectionSchema(
  name: r'ModeloCalculoIsar',
  id: 8826578617698289672,
  properties: {
    r'dataHora': PropertySchema(
      id: 0,
      name: r'dataHora',
      type: IsarType.dateTime,
    ),
    r'operandoA': PropertySchema(
      id: 1,
      name: r'operandoA',
      type: IsarType.double,
    ),
    r'operandoB': PropertySchema(
      id: 2,
      name: r'operandoB',
      type: IsarType.double,
    ),
    r'operador': PropertySchema(
      id: 3,
      name: r'operador',
      type: IsarType.string,
    ),
    r'resultado': PropertySchema(
      id: 4,
      name: r'resultado',
      type: IsarType.double,
    )
  },
  estimateSize: _modeloCalculoIsarEstimateSize,
  serialize: _modeloCalculoIsarSerialize,
  deserialize: _modeloCalculoIsarDeserialize,
  deserializeProp: _modeloCalculoIsarDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _modeloCalculoIsarGetId,
  getLinks: _modeloCalculoIsarGetLinks,
  attach: _modeloCalculoIsarAttach,
  version: '3.1.0+1',
);

int _modeloCalculoIsarEstimateSize(
  ModeloCalculoIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.operador.length * 3;
  return bytesCount;
}

void _modeloCalculoIsarSerialize(
  ModeloCalculoIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.dataHora);
  writer.writeDouble(offsets[1], object.operandoA);
  writer.writeDouble(offsets[2], object.operandoB);
  writer.writeString(offsets[3], object.operador);
  writer.writeDouble(offsets[4], object.resultado);
}

ModeloCalculoIsar _modeloCalculoIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ModeloCalculoIsar();
  object.dataHora = reader.readDateTime(offsets[0]);
  object.id = id;
  object.operandoA = reader.readDouble(offsets[1]);
  object.operandoB = reader.readDouble(offsets[2]);
  object.operador = reader.readString(offsets[3]);
  object.resultado = reader.readDouble(offsets[4]);
  return object;
}

P _modeloCalculoIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readDouble(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _modeloCalculoIsarGetId(ModeloCalculoIsar object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _modeloCalculoIsarGetLinks(
    ModeloCalculoIsar object) {
  return [];
}

void _modeloCalculoIsarAttach(
    IsarCollection<dynamic> col, Id id, ModeloCalculoIsar object) {
  object.id = id;
}

extension ModeloCalculoIsarQueryWhereSort
    on QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QWhere> {
  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ModeloCalculoIsarQueryWhere
    on QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QWhereClause> {
  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterWhereClause>
      idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension ModeloCalculoIsarQueryFilter on QueryBuilder<ModeloCalculoIsar,
    ModeloCalculoIsar, QFilterCondition> {
  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterFilterCondition>
      dataHoraEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dataHora',
        value: value,
      ));
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterFilterCondition>
      dataHoraGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dataHora',
        value: value,
      ));
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterFilterCondition>
      dataHoraLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dataHora',
        value: value,
      ));
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterFilterCondition>
      dataHoraBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dataHora',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterFilterCondition>
      operandoAEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'operandoA',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterFilterCondition>
      operandoBEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'operandoB',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterFilterCondition>
      operadorEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'operador',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterFilterCondition>
      resultadoEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'resultado',
        value: value,
        epsilon: epsilon,
      ));
    });
  }
}

extension ModeloCalculoIsarQueryObject on QueryBuilder<ModeloCalculoIsar,
    ModeloCalculoIsar, QFilterCondition> {}

extension ModeloCalculoIsarQueryLinks on QueryBuilder<ModeloCalculoIsar,
    ModeloCalculoIsar, QFilterCondition> {}

extension ModeloCalculoIsarQuerySortBy
    on QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QSortBy> {
  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterSortBy>
      sortByDataHora() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataHora', Sort.asc);
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterSortBy>
      sortByDataHoraDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataHora', Sort.desc);
    });
  }
}

extension ModeloCalculoIsarQuerySortThenBy
    on QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QSortThenBy> {
  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterSortBy>
      thenByDataHora() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataHora', Sort.asc);
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterSortBy>
      thenByDataHoraDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataHora', Sort.desc);
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }
}

extension ModeloCalculoIsarQueryWhereDistinct
    on QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QDistinct> {
  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QDistinct>
      distinctByDataHora() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dataHora');
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QDistinct>
      distinctByOperandoA() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'operandoA');
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QDistinct>
      distinctByOperandoB() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'operandoB');
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QDistinct>
      distinctByOperador({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'operador', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QDistinct>
      distinctByResultado() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'resultado');
    });
  }
}

extension ModeloCalculoIsarQueryProperty
    on QueryBuilder<ModeloCalculoIsar, ModeloCalculoIsar, QQueryProperty> {
  QueryBuilder<ModeloCalculoIsar, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ModeloCalculoIsar, DateTime, QQueryOperations>
      dataHoraProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dataHora');
    });
  }

  QueryBuilder<ModeloCalculoIsar, double, QQueryOperations>
      operandoAProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'operandoA');
    });
  }

  QueryBuilder<ModeloCalculoIsar, double, QQueryOperations>
      operandoBProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'operandoB');
    });
  }

  QueryBuilder<ModeloCalculoIsar, String, QQueryOperations>
      operadorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'operador');
    });
  }

  QueryBuilder<ModeloCalculoIsar, double, QQueryOperations>
      resultadoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'resultado');
    });
  }
}
