/// Testes unitários do Decorator OperacaoComLog.
///
/// OBJETIVO:
/// Verificar que o Decorator:
/// 1. Retorna o MESMO resultado que a operação interna
/// 2. Não altera o símbolo nem o nome da operação
/// 3. Funciona com qualquer Operacao (Soma, Divisao, etc.)
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/operacoes/divisao.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/operacoes/operacao_com_log.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/operacoes/soma.dart';
import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OperacaoComLog (Decorator)', () {
    test('deve retornar o mesmo resultado que a Soma sem log', () {
      final soma = Soma();
      final somaComLog = OperacaoComLog(soma);

      final semLog = soma.executar(2, 3);
      final comLog = somaComLog.executar(2, 3);

      expect(
        (comLog as Sucesso<double>).valor,
        equals((semLog as Sucesso<double>).valor),
      );
    });

    test('deve preservar o símbolo da operação interna', () {
      final somaComLog = OperacaoComLog(Soma());
      expect(somaComLog.simbolo, equals('+'));
    });

    test('deve preservar o nome da operação interna', () {
      final somaComLog = OperacaoComLog(Soma());
      expect(somaComLog.nome, equals('Soma'));
    });

    test('deve retornar Falha quando a operação interna retorna Falha', () {
      final divComLog = OperacaoComLog(Divisao());
      final resultado = divComLog.executar(10, 0);
      expect(resultado, isA<Falha<double>>());
    });

    test('deve funcionar com qualquer Operacao (Divisao)', () {
      final div = Divisao();
      final divComLog = OperacaoComLog(div);

      final semLog = div.executar(10, 2);
      final comLog = divComLog.executar(10, 2);

      expect(
        (comLog as Sucesso<double>).valor,
        equals((semLog as Sucesso<double>).valor),
      );
    });
  });
}
