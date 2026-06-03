/// Interface que toda ação do usuário na calculadora deve seguir.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Command                                  ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O Command encapsula uma AÇÃO como um objeto. Cada ação      ║
/// ║  sabe como se EXECUTAR e como se DESFAZER.                   ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Pense no Ctrl+Z do seu editor de texto. Cada tecla que      ║
/// ║  você pressiona vira um "comando" guardado numa pilha.       ║
/// ║  Ctrl+Z tira o último comando da pilha e chama desfazer().   ║
/// ║  Ctrl+Y (redo) recoloca o comando e chama executar().        ║
/// ║                                                              ║
/// ║  SEM Command (sem undo/redo possível):                       ║
/// ║    // O Cubit muda o estado diretamente:                     ║
/// ║    void digitarNumero(String n) {                            ║
/// ║      final novoVisor = state.textoVisor + n; // Sem rastro!  ║
/// ║      emit(CalculadoraDigitando(novoVisor));                  ║
/// ║    }                                                         ║
/// ║    // Não há como voltar atrás                               ║
/// ║                                                              ║
/// ║  COM Command (undo/redo disponível):                         ║
/// ║    void digitarNumero(String n) {                            ║
/// ║      final cmd = ComandoDigitar(n);    // Cria o comando     ║
/// ║      final novoEstado = _historico.executar(cmd, estado);    ║
/// ║      emit(...); // Emite o novo estado                       ║
/// ║    }                                                         ║
/// ║    void desfazer() {                                         ║
/// ║      final estado = _historico.desfazer(estadoAtual);        ║
/// ║      emit(...); // Volta ao estado anterior                  ║
/// ║    }                                                         ║
/// ║                                                              ║
/// ║  FLUXO COMPLETO:                                             ║
/// ║  1. Digita "5"  → ComandoDigitar("5").executar() → visor "5" ║
/// ║  2. Digita "3"  → ComandoDigitar("3").executar() → visor "53"║
/// ║  3. Desfaz (↩)  → ComandoDigitar("3").desfazer() → visor "5" ║
/// ║  4. Refaz (↪)   → ComandoDigitar("3").executar() → visor "53"║
/// ╚══════════════════════════════════════════════════════════════╝
///
/// CAMADA: Domínio — sem dependências do Flutter/BLoC.
library;

import 'estado_do_visor.dart';

/// Contrato que toda ação do usuário deve implementar.
abstract class ComandoCalculadora {
  const ComandoCalculadora();

  /// Executa a ação sobre o estado atual, retornando o novo estado.
  EstadoDoVisor executar(EstadoDoVisor estadoAtual);

  /// Desfaz a ação, retornando o estado que existia ANTES da execução.
  EstadoDoVisor desfazer(EstadoDoVisor estadoAtual);

  /// Descrição legível do comando (para debug e logs).
  String get descricao;
}
