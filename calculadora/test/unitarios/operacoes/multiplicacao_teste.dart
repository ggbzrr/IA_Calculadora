/// Testes unitários da operação Multiplicação.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/operacoes/multiplicacao.dart';
import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Multiplicacao', () {
    late Multiplicacao mult;

    setUp(() {
      mult = Multiplicacao();
    });

    test('deve retornar 21 ao multiplicar 3 × 7', () {
      final resultado = mult.executar(3, 7);
      expect((resultado as Sucesso<double>).valor, equals(21.0));
    });

    test('deve retornar 0 ao multiplicar por zero', () {
      final resultado = mult.executar(999, 0);
      expect((resultado as Sucesso<double>).valor, equals(0.0));
    });

    test('deve retornar negativo ao multiplicar positivo por negativo', () {
      final resultado = mult.executar(4, -3);
      expect((resultado as Sucesso<double>).valor, equals(-12.0));
    });

    test('deve retornar positivo ao multiplicar dois negativos', () {
      final resultado = mult.executar(-5, -5);
      expect((resultado as Sucesso<double>).valor, equals(25.0));
    });

    test('simbolo deve ser "×"', () {
      expect(mult.simbolo, equals('×'));
    });

    test('nome deve ser "Multiplicacao"', () {
      expect(mult.nome, equals('Multiplicação'));
    });
  });
}
