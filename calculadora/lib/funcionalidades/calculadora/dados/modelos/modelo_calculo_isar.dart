/// Modelo de dados para o banco Isar.
///
/// SOBRE O ISAR:
/// - Banco NoSQL orientado a objetos, feito para Flutter
/// - Não usa SQL — os dados são salvos como objetos Dart diretamente
/// - Usa ANOTAÇÕES (@collection, @Id) para definir o schema
/// - Gera código automaticamente via build_runner
/// - Suporte NATIVO a streams (watch) — perfeito para o Padrão Observer
///
/// DIFERENÇA ENTRE MODELO e ENTIDADE:
/// ─────────────────────────────────────────────────────────────────
/// Entidade (Calculo): é do Domínio, imutável, sem anotações de banco
/// Modelo (ModeloCalculoIsar): é da camada de Dados, tem anotações do Isar
///
/// O MOTIVO de ter classes separadas:
/// Se misturássemos, a entidade do Domínio dependeria do Isar,
/// violando a regra de que o Domínio não conhece frameworks externos.
/// Com o Adapter fazendo a conversão, as camadas permanecem isoladas.
///
/// CAMADA: Dados.
library;

import 'package:isar/isar.dart';

// Este arquivo é necessário: gerado pelo build_runner para o Isar
part 'modelo_calculo_isar.g.dart';

/// Modelo persistido no banco Isar.
///
/// @collection: marca a classe como uma "collection" do Isar
/// (equivalente a uma tabela no SQL)
@collection
class ModeloCalculoIsar {
  /// ID único gerado automaticamente pelo Isar.
  /// @Id marca o campo como chave primária.
  Id id = Isar.autoIncrement;

  /// Primeiro operando (ex: 10.0 em "10 + 5").
  late double operandoA;

  /// Segundo operando (ex: 5.0 em "10 + 5").
  late double operandoB;

  /// Símbolo do operador (+, -, ×, ÷).
  late String operador;

  /// Resultado da operação (ex: 15.0).
  late double resultado;

  /// Data e hora do cálculo — necessária para ordenação e exibição.
  late DateTime dataHora;
}
