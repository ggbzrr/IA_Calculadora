/// Testes unitários do CalculadoraCubit.
///
/// Usa mocktail para substituir as dependências reais por mocks,
/// permitindo testar o Cubit em isolamento — sem banco de dados,
/// sem rede, sem qualquer infraestrutura externa.
library;

import 'package:bloc_test/bloc_test.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/calculadora_cubit.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/calculadora_estado.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/casos_de_uso/realizar_calculo.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';
import 'package:calculadora/nucleo/eventos/evento_do_app.dart';
import 'package:calculadora/nucleo/eventos/mediador_de_eventos.dart';
import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// ─── Mocks ────────────────────────────────────────────────────────────────
class MockRealizarCalculo extends Mock implements RealizarCalculo {}
class MockMediadorDeEventos extends Mock implements MediadorDeEventos {}

// Fallback para mocktail — usado com any() em parâmetros de EventoDoApp
class FakeEventoDoApp extends Fake implements EventoDoApp {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeEventoDoApp());
  });

  group('CalculadoraCubit', () {
    late MockRealizarCalculo mockRealizarCalculo;
    late MockMediadorDeEventos mockMediador;

    setUp(() {
      mockRealizarCalculo = MockRealizarCalculo();
      mockMediador = MockMediadorDeEventos();
    });

    CalculadoraCubit criarCubit() => CalculadoraCubit(
          realizarCalculo: mockRealizarCalculo,
          mediador: mockMediador,
        );

    test('estado inicial deve ser CalculadoraInicial', () {
      final cubit = criarCubit();
      expect(cubit.state, isA<CalculadoraInicial>());
      cubit.close();
    });

    blocTest<CalculadoraCubit, CalculadoraEstado>(
      'digitarNumero deve emitir CalculadoraDigitando com texto correto',
      build: criarCubit,
      act: (cubit) => cubit.digitarNumero('5'),
      expect: () => [
        isA<CalculadoraDigitando>()
            .having((e) => e.textoVisor, 'textoVisor', '5'),
      ],
    );

    blocTest<CalculadoraCubit, CalculadoraEstado>(
      'digitarNumero múltiplas vezes deve concatenar dígitos',
      build: criarCubit,
      act: (cubit) {
        cubit.digitarNumero('5');
        cubit.digitarNumero('3');
      },
      expect: () => [
        isA<CalculadoraDigitando>()
            .having((e) => e.textoVisor, 'textoVisor', '5'),
        isA<CalculadoraDigitando>()
            .having((e) => e.textoVisor, 'textoVisor', '53'),
      ],
    );

    blocTest<CalculadoraCubit, CalculadoraEstado>(
      'limpar deve resetar o visor para "0"',
      build: criarCubit,
      act: (cubit) {
        cubit.digitarNumero('5');
        cubit.limpar();
      },
      expect: () => [
        isA<CalculadoraDigitando>()
            .having((e) => e.textoVisor, 'textoVisor', '5'),
        isA<CalculadoraDigitando>()
            .having((e) => e.textoVisor, 'textoVisor', '0'),
      ],
    );

    blocTest<CalculadoraCubit, CalculadoraEstado>(
      'calcular com sucesso deve emitir CalculadoraResultado',
      build: () {
        final calculo = Calculo(
          operandoA: 2,
          operandoB: 3,
          operador: '+',
          resultado: 5,
          dataHora: DateTime(2026),
        );
        when(() => mockRealizarCalculo.executar(
              operandoA: any(named: 'operandoA'),
              operador: any(named: 'operador'),
              operandoB: any(named: 'operandoB'),
            )).thenAnswer((_) async => Sucesso(calculo));
        when(() => mockMediador.publicar(any())).thenReturn(null);
        return criarCubit();
      },
      act: (cubit) async {
        cubit.digitarNumero('2');
        cubit.selecionarOperador('+');
        cubit.digitarNumero('3');
        await cubit.calcular();
      },
      expect: () => [
        isA<CalculadoraDigitando>(), // após digitarNumero('2')
        isA<CalculadoraDigitando>(), // após escolherOperador
        isA<CalculadoraDigitando>(), // após digitarNumero('3')
        isA<CalculadoraResultado>(), // após calcular()
      ],
    );

    blocTest<CalculadoraCubit, CalculadoraEstado>(
      'desfazer deve reverter última ação e emitir estado atualizado',
      build: criarCubit,
      act: (cubit) {
        cubit.digitarNumero('5');
        cubit.desfazer();
      },
      expect: () => [
        isA<CalculadoraDigitando>()
            .having((e) => e.textoVisor, 'textoVisor', '5'),
        isA<CalculadoraDigitando>()
            .having((e) => e.textoVisor, 'textoVisor', '0'),
      ],
    );
  });
}
