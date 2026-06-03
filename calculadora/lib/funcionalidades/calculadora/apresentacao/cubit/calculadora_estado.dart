/// Estados da calculadora emitidos pelo [CalculadoraCubit].
///
/// PADRÃO: BLoC/Cubit — estados imutáveis que a UI consome.
///
/// Por que sealed class?
/// Garante que o compilador Dart verifique se tratamos TODOS os estados
/// em cada switch. Se um novo estado for adicionado, o Dart avisa
/// em todos os lugares onde falta o tratamento.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';
import 'package:equatable/equatable.dart';

/// Classe base selada — só pode ser um dos subtipos abaixo.
sealed class CalculadoraEstado extends Equatable {
  const CalculadoraEstado();
}

/// Estado inicial — visor mostra "0", sem operandos ou operador.
final class CalculadoraInicial extends CalculadoraEstado {
  const CalculadoraInicial();

  @override
  List<Object> get props => [];
}

/// Usuário está digitando — visor mostra o número sendo composto.
final class CalculadoraDigitando extends CalculadoraEstado {
  /// Texto atual do visor (ex: "123", "3.14").
  final String textoVisor;

  /// Primeiro operando já registrado (null se ainda digitando o primeiro).
  final double? operandoA;

  /// Operador selecionado (null se ainda não escolheu).
  final String? operador;

  /// Se true, o próximo dígito substituirá o visor (início do operandoB).
  final bool aguardandoOperandoB;

  /// Se há ações para desfazer — controla o botão ↩.
  final bool podeDesfazer;

  /// Se há ações para refazer — controla o botão ↪.
  final bool podeRefazer;

  const CalculadoraDigitando({
    required this.textoVisor,
    this.operandoA,
    this.operador,
    this.aguardandoOperandoB = false,
    this.podeDesfazer = false,
    this.podeRefazer = false,
  });

  @override
  List<Object?> get props => [
        textoVisor,
        operandoA,
        operador,
        aguardandoOperandoB,
        podeDesfazer,
        podeRefazer,
      ];
}

/// Cálculo concluído com sucesso — visor mostra o resultado.
final class CalculadoraResultado extends CalculadoraEstado {
  /// O cálculo completo (operandos, operador, resultado, dataHora).
  final Calculo calculo;

  final bool podeDesfazer;
  final bool podeRefazer;

  const CalculadoraResultado({
    required this.calculo,
    this.podeDesfazer = false,
    this.podeRefazer = false,
  });

  @override
  List<Object> get props => [calculo, podeDesfazer, podeRefazer];
}

/// Erro no cálculo — visor mostra mensagem de erro.
final class CalculadoraErro extends CalculadoraEstado {
  /// Mensagem de erro exibida no visor (ex: "Erro: divisão por zero.").
  final String mensagem;

  const CalculadoraErro({required this.mensagem});

  @override
  List<Object> get props => [mensagem];
}
