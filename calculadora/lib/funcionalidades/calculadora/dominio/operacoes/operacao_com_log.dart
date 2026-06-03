/// Decorator que adiciona logging a QUALQUER operação existente.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Decorator                                ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O Decorator "envolve" um objeto existente para adicionar    ║
/// ║  comportamento EXTRA, sem modificar a classe original.       ║
/// ║  Ele implementa a MESMA interface do objeto que envolve,     ║
/// ║  por isso pode ser usado no lugar do original.               ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Pense em decorar um presente. O presente (objeto original)  ║
/// ║  continua o mesmo — você só adiciona papel de embrulho,      ║
/// ║  laço e etiqueta (comportamento extra) por fora.             ║
/// ║                                                              ║
/// ║  SEM Decorator (modificando a classe original — RUIM):       ║
/// ║    class Soma implements Operacao {                           ║
/// ║      executar(a, b) {                                        ║
/// ║        debugPrint('LOG: soma $a + $b'); // Poluiu a classe!  ║
/// ║        return Sucesso(a + b);                                ║
/// ║      }                                                       ║
/// ║    }                                                         ║
/// ║    // Agora TODA Soma loga, não há como desligar             ║
/// ║                                                              ║
/// ║  COM Decorator (classe original intacta — BOM):              ║
/// ║    final somaComLog = OperacaoComLog(Soma());                ║
/// ║    somaComLog.executar(2, 3); // Loga e delega para Soma     ║
/// ║    // Para desligar: use Soma() diretamente, sem decorator   ║
/// ║                                                              ║
/// ║  COMPOSIÇÃO de Decorators (possível com este padrão):        ║
/// ║    final op = OperacaoComLog(OperacaoComCache(Soma()));       ║
/// ║    // Agora a Soma tem log E cache!                          ║
/// ║                                                              ║
/// ║  BENEFÍCIOS:                                                 ║
/// ║  1. Soma, Subtracao, etc. ficam LIMPAS — sem código de log   ║
/// ║  2. O log pode ser ligado/desligado sem alterar nada         ║
/// ║  3. O Decorator pode ser combinado com outros decorators      ║
/// ╚══════════════════════════════════════════════════════════════╝
///
/// CAMADA: Domínio — sem dependências externas (só usa debugPrint).
library;

import 'package:flutter/foundation.dart'; // debugPrint
import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'operacao.dart';

/// Decorator que registra cada operação no console de debug.
///
/// Implementa [Operacao] — pode ser usado em qualquer lugar onde
/// uma Operacao é esperada. O código externo nem sabe que é um decorator.
class OperacaoComLog implements Operacao {
  /// A operação REAL que será executada (o "presente dentro do embrulho").
  final Operacao _operacaoInterna;

  const OperacaoComLog(this._operacaoInterna);

  @override
  Resultado<double> executar(double a, double b) {
    // ─── ANTES: registra a entrada ──────────────────────────────
    debugPrint(
      '[CALC LOG] ${_operacaoInterna.nome}: $a ${_operacaoInterna.simbolo} $b',
    );

    // ─── DELEGA para a operação real ────────────────────────────
    // O Decorator não faz o cálculo — ele chama quem sabe fazer
    final resultado = _operacaoInterna.executar(a, b);

    // ─── DEPOIS: registra o resultado ───────────────────────────
    switch (resultado) {
      case Sucesso(:final valor):
        debugPrint('[CALC LOG] ${_operacaoInterna.nome}: resultado = $valor');
      case Falha(:final mensagem):
        debugPrint('[CALC LOG] ${_operacaoInterna.nome}: ERRO = $mensagem');
    }

    // Retorna o mesmo resultado que a operação interna retornou
    // O Decorator nunca altera o resultado — só adiciona comportamento
    return resultado;
  }

  /// Delega o símbolo para a operação interna.
  /// O Decorator é "transparente" — não muda a identidade da operação.
  @override
  String get simbolo => _operacaoInterna.simbolo;

  /// Delega o nome para a operação interna.
  @override
  String get nome => _operacaoInterna.nome;
}
