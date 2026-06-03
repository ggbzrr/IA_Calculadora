/// Testes unitários do padrão Command — HistoricoDeComandos (undo/redo).
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/comandos/comando_digitar.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/comandos/comando_limpar.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/comandos/estado_do_visor.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/comandos/historico_de_comandos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HistoricoDeComandos (Command — undo/redo)', () {
    late HistoricoDeComandos historico;
    late EstadoDoVisor estadoInicial;

    setUp(() {
      historico = HistoricoDeComandos();
      estadoInicial = const EstadoDoVisor();
    });

    test('podeDesfazer deve ser false inicialmente', () {
      expect(historico.podeDesfazer, isFalse);
    });

    test('podeRefazer deve ser false inicialmente', () {
      expect(historico.podeRefazer, isFalse);
    });

    test('deve executar ComandoDigitar e atualizar o visor', () {
      final estado = historico.executar(ComandoDigitar('5'), estadoInicial);
      expect(estado.textoVisor, equals('5'));
    });

    test('podeDesfazer deve ser true após executar um comando', () {
      historico.executar(ComandoDigitar('5'), estadoInicial);
      expect(historico.podeDesfazer, isTrue);
    });

    test('deve desfazer o último dígito digitado', () {
      var estado = historico.executar(ComandoDigitar('5'), estadoInicial);
      estado = historico.executar(ComandoDigitar('3'), estado);
      expect(estado.textoVisor, equals('53'));

      estado = historico.desfazer(estado);
      expect(estado.textoVisor, equals('5'));
    });

    test('podeRefazer deve ser true após desfazer', () {
      var estado = historico.executar(ComandoDigitar('5'), estadoInicial);
      historico.desfazer(estado);
      expect(historico.podeRefazer, isTrue);
    });

    test('deve refazer o comando desfeito', () {
      var estado = historico.executar(ComandoDigitar('5'), estadoInicial);
      estado = historico.executar(ComandoDigitar('3'), estado);
      estado = historico.desfazer(estado);
      expect(estado.textoVisor, equals('5'));

      estado = historico.refazer(estado);
      expect(estado.textoVisor, equals('53'));
    });

    test('deve limpar pilha de refazer ao executar novo comando', () {
      // Digita "5", desfaz, depois digita "7"
      // A pilha de refazer deve ser zerada
      var estado = historico.executar(ComandoDigitar('5'), estadoInicial);
      estado = historico.desfazer(estado);
      expect(historico.podeRefazer, isTrue);

      historico.executar(ComandoDigitar('7'), estado);
      expect(historico.podeRefazer, isFalse);
    });

    test('desfazer com pilha vazia não deve alterar estado', () {
      final estadoRetornado = historico.desfazer(estadoInicial);
      expect(estadoRetornado.textoVisor, equals(estadoInicial.textoVisor));
    });

    test('refazer com pilha vazia não deve alterar estado', () {
      var estado = historico.executar(ComandoDigitar('5'), estadoInicial);
      final estadoRetornado = historico.refazer(estado);
      // Sem nada para refazer, estado permanece igual
      expect(estadoRetornado.textoVisor, equals(estado.textoVisor));
    });

    test('ComandoLimpar deve resetar o visor para 0', () {
      var estado = historico.executar(ComandoDigitar('9'), estadoInicial);
      estado = historico.executar(ComandoLimpar(), estado);
      expect(estado.textoVisor, equals('0'));
    });

    test('deve desfazer ComandoLimpar restaurando estado anterior', () {
      var estado = historico.executar(ComandoDigitar('9'), estadoInicial);
      estado = historico.executar(ComandoLimpar(), estado);
      estado = historico.desfazer(estado);
      expect(estado.textoVisor, equals('9'));
    });
  });
}
