/// Comando que limpa o visor (botão C).
///
/// PADRÃO: Command — implementação concreta de [ComandoCalculadora].
/// CAMADA: Domínio.
library;

import 'comando_calculadora.dart';
import 'estado_do_visor.dart';

/// Encapsula a ação de limpar completamente o visor.
class ComandoLimpar implements ComandoCalculadora {
  /// Estado salvo ANTES da limpeza, necessário para o desfazer().
  EstadoDoVisor? _estadoAnterior;

  ComandoLimpar();

  @override
  EstadoDoVisor executar(EstadoDoVisor estadoAtual) {
    // Salva o estado atual para poder desfazer
    _estadoAnterior = estadoAtual;
    // Retorna ao estado inicial (visor = "0", sem operandos, sem operador)
    return EstadoDoVisor.inicial;
  }

  @override
  EstadoDoVisor desfazer(EstadoDoVisor estadoAtual) {
    // Restaura o estado que existia antes de limpar
    return _estadoAnterior ?? EstadoDoVisor.inicial;
  }

  @override
  String get descricao => 'Limpar visor';
}

/// Comando que apaga o último dígito (botão ⌫).
class ComandoApagarUltimo implements ComandoCalculadora {
  EstadoDoVisor? _estadoAnterior;

  ComandoApagarUltimo();

  @override
  EstadoDoVisor executar(EstadoDoVisor estadoAtual) {
    _estadoAnterior = estadoAtual;
    final texto = estadoAtual.textoVisor;
    if (texto.length <= 1) {
      return estadoAtual.copiarCom(textoVisor: '0');
    }
    return estadoAtual.copiarCom(
      textoVisor: texto.substring(0, texto.length - 1),
    );
  }

  @override
  EstadoDoVisor desfazer(EstadoDoVisor estadoAtual) {
    return _estadoAnterior ?? EstadoDoVisor.inicial;
  }

  @override
  String get descricao => 'Apagar último dígito';
}
