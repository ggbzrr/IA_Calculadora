/// Comando que seleciona um operador (+, -, ×, ÷).
///
/// PADRÃO: Command — implementação concreta de [ComandoCalculadora].
/// CAMADA: Domínio.
///
/// executar(): salva o operandoA e aguarda o operandoB
/// desfazer(): restaura o estado anterior à seleção do operador
library;

import 'comando_calculadora.dart';
import 'estado_do_visor.dart';

/// Encapsula a ação de escolher um operador matemático.
class ComandoEscolherOperador implements ComandoCalculadora {
  /// O símbolo do operador escolhido ("+", "-", "×", "÷").
  final String operador;

  /// Estado salvo ANTES da execução, necessário para o desfazer().
  /// É preenchido no momento do executar().
  EstadoDoVisor? _estadoAnterior;

  ComandoEscolherOperador(this.operador);

  @override
  EstadoDoVisor executar(EstadoDoVisor estadoAtual) {
    // Guarda o estado anterior para o desfazer()
    _estadoAnterior = estadoAtual;

    // Converte o texto do visor para double (o operandoA)
    final operandoA = double.tryParse(estadoAtual.textoVisor) ?? 0.0;

    // Atualiza o estado: guarda o operandoA e aguarda o operandoB
    return estadoAtual.copiarCom(
      operandoA: operandoA,
      operador: operador,
      aguardandoOperandoB: true,
    );
  }

  @override
  EstadoDoVisor desfazer(EstadoDoVisor estadoAtual) {
    // Restaura o estado exato de antes da seleção do operador
    return _estadoAnterior ?? EstadoDoVisor.inicial;
  }

  @override
  String get descricao => 'Escolher operador "$operador"';
}
