/// Estado simplificado do visor, usado pelos Comandos.
///
/// Esta classe é separada do [CalculadoraEstado] (do Cubit) para
/// manter o Padrão Command independente do framework BLoC.
/// Os comandos operam sobre este estado simples, e o Cubit
/// converte para os estados da UI.
///
/// CAMADA: Domínio — sem dependências do Flutter/BLoC.
library;

import 'package:equatable/equatable.dart';

/// Representa o estado atual do visor da calculadora.
class EstadoDoVisor extends Equatable {
  /// Texto atualmente exibido no visor (ex: "123", "3.14").
  final String textoVisor;

  /// Primeiro operando já digitado (null se ainda não digitou).
  final double? operandoA;

  /// Operador selecionado (null se ainda não escolheu).
  final String? operador;

  /// Se true, o usuário acabou de selecionar um operador e o visor
  /// será substituído ao digitar o próximo número.
  final bool aguardandoOperandoB;

  const EstadoDoVisor({
    this.textoVisor = '0',
    this.operandoA,
    this.operador,
    this.aguardandoOperandoB = false,
  });

  /// Estado inicial da calculadora.
  static const inicial = EstadoDoVisor();

  /// Cria uma cópia com campos alterados (imutabilidade).
  EstadoDoVisor copiarCom({
    String? textoVisor,
    double? operandoA,
    String? operador,
    bool? aguardandoOperandoB,
    bool limparOperandoA = false,
    bool limparOperador = false,
  }) {
    return EstadoDoVisor(
      textoVisor: textoVisor ?? this.textoVisor,
      operandoA: limparOperandoA ? null : (operandoA ?? this.operandoA),
      operador: limparOperador ? null : (operador ?? this.operador),
      aguardandoOperandoB: aguardandoOperandoB ?? this.aguardandoOperandoB,
    );
  }

  @override
  List<Object?> get props => [textoVisor, operandoA, operador, aguardandoOperandoB];

  @override
  String toString() =>
      'EstadoDoVisor(visor: "$textoVisor", opA: $operandoA, op: $operador, aguardando: $aguardandoOperandoB)';
}
