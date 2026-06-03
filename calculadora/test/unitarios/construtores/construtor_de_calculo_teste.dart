/// Testes unitários do Builder ConstrutorDeCalculo.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/construtores/construtor_de_calculo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ConstrutorDeCalculo (Builder)', () {
    test('deve construir Calculo com todos os campos preenchidos', () {
      final data = DateTime(2026, 4, 20, 14, 30);
      final calculo = ConstrutorDeCalculo()
          .comOperandoA(10)
          .comOperandoB(5)
          .comOperador('+')
          .comResultado(15)
          .comDataHora(data)
          .construir();

      expect(calculo.operandoA, equals(10.0));
      expect(calculo.operandoB, equals(5.0));
      expect(calculo.operador, equals('+'));
      expect(calculo.resultado, equals(15.0));
      expect(calculo.dataHora, equals(data));
    });

    test('deve usar DateTime.now() quando dataHora não informado', () {
      final antes = DateTime.now();
      final calculo = ConstrutorDeCalculo()
          .comOperandoA(1)
          .comOperandoB(1)
          .comOperador('+')
          .comResultado(2)
          .construir();
      final depois = DateTime.now();

      expect(
        calculo.dataHora.isAfter(antes) || calculo.dataHora.isAtSameMomentAs(antes),
        isTrue,
      );
      expect(
        calculo.dataHora.isBefore(depois) || calculo.dataHora.isAtSameMomentAs(depois),
        isTrue,
      );
    });

    test('deve lançar ArgumentError quando operandoA não informado', () {
      expect(
        () => ConstrutorDeCalculo()
            .comOperandoB(5)
            .comOperador('+')
            .comResultado(5)
            .construir(),
        throwsArgumentError,
      );
    });

    test('deve lançar ArgumentError quando operandoB não informado', () {
      expect(
        () => ConstrutorDeCalculo()
            .comOperandoA(10)
            .comOperador('+')
            .comResultado(10)
            .construir(),
        throwsArgumentError,
      );
    });

    test('deve lançar ArgumentError quando operador não informado', () {
      expect(
        () => ConstrutorDeCalculo()
            .comOperandoA(10)
            .comOperandoB(5)
            .comResultado(15)
            .construir(),
        throwsArgumentError,
      );
    });

    test('deve lançar ArgumentError quando resultado não informado', () {
      expect(
        () => ConstrutorDeCalculo()
            .comOperandoA(10)
            .comOperandoB(5)
            .comOperador('+')
            .construir(),
        throwsArgumentError,
      );
    });

    test('deve aceitar id opcional', () {
      final calculo = ConstrutorDeCalculo()
          .comId(42)
          .comOperandoA(1)
          .comOperandoB(1)
          .comOperador('+')
          .comResultado(2)
          .construir();

      expect(calculo.id, equals(42));
    });

    test('id deve ser null quando não informado', () {
      final calculo = ConstrutorDeCalculo()
          .comOperandoA(1)
          .comOperandoB(1)
          .comOperador('+')
          .comResultado(2)
          .construir();

      expect(calculo.id, isNull);
    });
  });
}
