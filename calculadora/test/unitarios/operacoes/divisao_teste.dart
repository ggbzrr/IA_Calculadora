/// Testes unitários da operação Divisão.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/operacoes/divisao.dart';
import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Divisao', () {
    late Divisao div;

    setUp(() {
      div = Divisao();
    });

    test('deve retornar 4 ao dividir 8 ÷ 2', () {
      final resultado = div.executar(8, 2);
      expect((resultado as Sucesso<double>).valor, equals(4.0));
    });

    test('deve retornar Falha ao dividir por zero', () {
      final resultado = div.executar(10, 0);
      expect(resultado, isA<Falha<double>>());
    });

    test('mensagem de erro deve mencionar divisão por zero', () {
      final resultado = div.executar(10, 0) as Falha<double>;
      expect(resultado.mensagem.toLowerCase(), contains('zero'));
    });

    test('deve retornar 0 ao dividir zero por qualquer número', () {
      final resultado = div.executar(0, 5);
      expect((resultado as Sucesso<double>).valor, equals(0.0));
    });

    test('deve lidar com divisão decimal (1/3 ≈ 0.333)', () {
      final resultado = div.executar(1, 3);
      expect((resultado as Sucesso<double>).valor, closeTo(0.333, 0.001));
    });

    test('deve retornar negativo ao dividir positivo por negativo', () {
      final resultado = div.executar(10, -2);
      expect((resultado as Sucesso<double>).valor, equals(-5.0));
    });

    test('simbolo deve ser "÷"', () {
      expect(div.simbolo, equals('÷'));
    });

    test('nome deve ser "Divisao"', () {
      expect(div.nome, equals('Divisão'));
    });
  });
}
