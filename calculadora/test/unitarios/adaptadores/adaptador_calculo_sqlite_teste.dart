/// Testes unitários do Adapter AdaptadorCalculoSQLite.
///
/// OBJETIVO:
/// Verificar que a conversão entidade ↔ Map (SQLite) é fiel —
/// ou seja, uma "viagem de ida e volta" (round-trip) produz
/// um objeto idêntico ao original.
library;

import 'package:calculadora/funcionalidades/calculadora/dados/adaptadores/adaptador_calculo_sqlite.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AdaptadorCalculoSQLite (Adapter)', () {
    late AdaptadorCalculoSQLite adaptador;
    late Calculo calculoOriginal;

    setUp(() {
      adaptador = AdaptadorCalculoSQLite();
      calculoOriginal = Calculo(
        id: 1,
        operandoA: 10.0,
        operandoB: 5.0,
        operador: '+',
        resultado: 15.0,
        dataHora: DateTime(2026, 4, 20, 14, 30),
      );
    });

    test('deEntidade deve produzir Map com todos os campos corretos', () {
      final mapa = adaptador.deEntidade(calculoOriginal);

      expect(mapa['operando_a'], equals(10.0));
      expect(mapa['operando_b'], equals(5.0));
      expect(mapa['operador'], equals('+'));
      expect(mapa['resultado'], equals(15.0));
      expect(mapa['data_hora'], isA<String>());
    });

    test('paraEntidade deve reconstruir Calculo a partir do Map', () {
      final mapa = {
        'id': 1,
        'operando_a': 10.0,
        'operando_b': 5.0,
        'operador': '+',
        'resultado': 15.0,
        'data_hora': DateTime(2026, 4, 20, 14, 30).toIso8601String(),
      };

      final calculo = adaptador.paraEntidade(mapa);

      expect(calculo.operandoA, equals(10.0));
      expect(calculo.operandoB, equals(5.0));
      expect(calculo.operador, equals('+'));
      expect(calculo.resultado, equals(15.0));
    });

    test('round-trip: Calculo → Map → Calculo deve ser idêntico', () {
      final mapa = adaptador.deEntidade(calculoOriginal);
      // Adiciona o id ao mapa (o banco o retorna, mas deEntidade não o inclui)
      final mapaComId = {...mapa, 'id': calculoOriginal.id};
      final reconstruido = adaptador.paraEntidade(mapaComId);

      expect(reconstruido, equals(calculoOriginal));
    });

    test('deEntidade não deve incluir o campo id (gerado pelo banco)', () {
      final mapa = adaptador.deEntidade(calculoOriginal);
      expect(mapa.containsKey('id'), isFalse);
    });
  });
}
