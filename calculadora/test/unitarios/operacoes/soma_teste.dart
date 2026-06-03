/// Testes unitários da operação Soma.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/operacoes/soma.dart';
import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Soma', () {
    late Soma soma;

    setUp(() {
      soma = Soma();
    });

    test('deve retornar 5 ao somar 2 + 3', () {
      final resultado = soma.executar(2, 3);
      expect(resultado, isA<Sucesso<double>>());
      expect((resultado as Sucesso<double>).valor, equals(5.0));
    });

    test('deve retornar 0 ao somar número com seu oposto', () {
      final resultado = soma.executar(7, -7);
      expect((resultado as Sucesso<double>).valor, equals(0.0));
    });

    test('deve somar números decimais corretamente', () {
      final resultado = soma.executar(0.1, 0.2);
      expect((resultado as Sucesso<double>).valor, closeTo(0.3, 0.0001));
    });

    test('deve retornar o mesmo número ao somar com zero', () {
      final resultado = soma.executar(42, 0);
      expect((resultado as Sucesso<double>).valor, equals(42.0));
    });

    test('simbolo deve ser "+"', () {
      expect(soma.simbolo, equals('+'));
    });

    test('nome deve ser "Soma"', () {
      expect(soma.nome, equals('Soma'));
    });
  });
}
