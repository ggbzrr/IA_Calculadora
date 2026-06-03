/// Testes unitários da operação Subtração.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/operacoes/subtracao.dart';
import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Subtracao', () {
    late Subtracao sub;

    setUp(() {
      sub = Subtracao();
    });

    test('deve retornar 4 ao subtrair 10 - 6', () {
      final resultado = sub.executar(10, 6);
      expect((resultado as Sucesso<double>).valor, equals(4.0));
    });

    test('deve retornar negativo quando subtraendo maior que minuendo', () {
      final resultado = sub.executar(3, 7);
      expect((resultado as Sucesso<double>).valor, equals(-4.0));
    });

    test('deve retornar 0 ao subtrair número de si mesmo', () {
      final resultado = sub.executar(5, 5);
      expect((resultado as Sucesso<double>).valor, equals(0.0));
    });

    test('simbolo deve ser "-"', () {
      expect(sub.simbolo, equals('-'));
    });

    test('nome deve ser "Subtracao"', () {
      expect(sub.nome, equals('Subtração'));
    });
  });
}
