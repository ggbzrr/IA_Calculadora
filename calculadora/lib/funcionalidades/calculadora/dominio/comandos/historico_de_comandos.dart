/// Gerenciador das pilhas de desfazer e refazer.
///
/// PADRÃO: Command — componente central do mecanismo de undo/redo.
/// CAMADA: Domínio — sem dependências do Flutter/BLoC.
///
/// COMO FUNCIONA:
/// ┌─────────────────────────────────────────────────────────────┐
/// │  Pilha Desfazer (undo)      Pilha Refazer (redo)            │
/// │  ┌──────────────────┐       ┌──────────────────┐            │
/// │  │ ComandoDigitar(3)│ ←top  │                  │            │
/// │  │ ComandoDigitar(5)│       │                  │            │
/// │  │ ComandoLimpar()  │       │                  │            │
/// │  └──────────────────┘       └──────────────────┘            │
/// │                                                             │
/// │  Após desfazer():                                           │
/// │  ┌──────────────────┐       ┌──────────────────┐            │
/// │  │ ComandoDigitar(5)│ ←top  │ ComandoDigitar(3)│ ←top       │
/// │  │ ComandoLimpar()  │       │                  │            │
/// │  └──────────────────┘       └──────────────────┘            │
/// │                                                             │
/// │  Após novo executar() (qualquer comando):                    │
/// │  A pilha de refazer é LIMPA — comportamento padrão          │
/// │  (igual ao Ctrl+Z do Word/VSCode)                           │
/// └─────────────────────────────────────────────────────────────┘
library;

import 'comando_calculadora.dart';
import 'estado_do_visor.dart';

/// Gerencia as pilhas de undo/redo e coordena a execução dos comandos.
class HistoricoDeComandos {
  /// Pilha de comandos executados (candidatos ao desfazer).
  final List<ComandoCalculadora> _pilhaDesfazer = [];

  /// Pilha de comandos desfeitos (candidatos ao refazer).
  final List<ComandoCalculadora> _pilhaRefazer = [];

  /// Indica se há algo para desfazer.
  bool get podeDesfazer => _pilhaDesfazer.isNotEmpty;

  /// Indica se há algo para refazer.
  bool get podeRefazer => _pilhaRefazer.isNotEmpty;

  /// Executa um comando e empilha no histórico de desfazer.
  ///
  /// REGRA IMPORTANTE: ao executar um novo comando, a pilha de refazer
  /// é LIMPA. Isso segue o comportamento padrão de editores de texto:
  /// após desfazer algo e fazer uma ação nova, o "futuro" é apagado.
  EstadoDoVisor executar(
    ComandoCalculadora comando,
    EstadoDoVisor estadoAtual,
  ) {
    // Executa o comando e obtém o novo estado
    final novoEstado = comando.executar(estadoAtual);

    // Empilha o comando executado
    _pilhaDesfazer.add(comando);

    // Limpa o redo — nova ação invalida o "futuro"
    _pilhaRefazer.clear();

    return novoEstado;
  }

  /// Desfaz o último comando executado.
  ///
  /// Se não há nada para desfazer, retorna o estado atual sem alteração.
  EstadoDoVisor desfazer(EstadoDoVisor estadoAtual) {
    if (!podeDesfazer) return estadoAtual;

    // Remove o último comando da pilha de desfazer
    final comando = _pilhaDesfazer.removeLast();

    // Aplica o desfazer e obtém o estado anterior
    final estadoAnterior = comando.desfazer(estadoAtual);

    // Move o comando para a pilha de refazer
    _pilhaRefazer.add(comando);

    return estadoAnterior;
  }

  /// Refaz o último comando desfeito.
  ///
  /// Se não há nada para refazer, retorna o estado atual sem alteração.
  EstadoDoVisor refazer(EstadoDoVisor estadoAtual) {
    if (!podeRefazer) return estadoAtual;

    // Remove o comando da pilha de refazer
    final comando = _pilhaRefazer.removeLast();

    // Executa o comando novamente
    final novoEstado = comando.executar(estadoAtual);

    // Move de volta para a pilha de desfazer
    _pilhaDesfazer.add(comando);

    return novoEstado;
  }

  /// Limpa ambas as pilhas (usado ao reiniciar a calculadora).
  void limpar() {
    _pilhaDesfazer.clear();
    _pilhaRefazer.clear();
  }
}
