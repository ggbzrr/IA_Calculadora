/// Comando que adiciona um dígito ao visor.
///
/// PADRÃO: Command — implementação concreta de [ComandoCalculadora].
/// CAMADA: Domínio.
///
/// executar(): concatena o dígito ao texto do visor
///   "5" + digitar("3") → "53"
///   "0" + digitar("7") → "7" (substitui o zero inicial)
///
/// desfazer(): remove o último caractere do visor
///   "53" + desfazer() → "5"
///   "5"  + desfazer() → "0" (volta ao estado inicial)
library;

import 'comando_calculadora.dart';
import 'estado_do_visor.dart';

/// Encapsula a ação de digitar um dígito ou ponto decimal.
class ComandoDigitar implements ComandoCalculadora {
  /// O dígito que será adicionado ("0" a "9" ou ".").
  final String digito;

  const ComandoDigitar(this.digito);

  @override
  EstadoDoVisor executar(EstadoDoVisor estadoAtual) {
    // Se está aguardando o segundo operando, o visor é substituído
    // (não concatenado) ao digitar o primeiro dígito do operandoB
    if (estadoAtual.aguardandoOperandoB) {
      return estadoAtual.copiarCom(
        textoVisor: digito,
        aguardandoOperandoB: false,
      );
    }

    // Evita múltiplos pontos decimais
    if (digito == '.' && estadoAtual.textoVisor.contains('.')) {
      return estadoAtual; // Ignora — estado não muda
    }

    // Substitui o "0" inicial pelo dígito digitado
    // (ex: visor mostra "0", usuário digita "5" → mostra "5", não "05")
    if (estadoAtual.textoVisor == '0' && digito != '.') {
      return estadoAtual.copiarCom(textoVisor: digito);
    }

    // Concatena o dígito ao texto atual
    return estadoAtual.copiarCom(
      textoVisor: estadoAtual.textoVisor + digito,
    );
  }

  @override
  EstadoDoVisor desfazer(EstadoDoVisor estadoAtual) {
    final texto = estadoAtual.textoVisor;

    // Se só tem um caractere (ou é "0"), volta ao estado inicial do visor
    if (texto.length <= 1) {
      return estadoAtual.copiarCom(textoVisor: '0');
    }

    // Remove o último caractere (desfaz a digitação)
    return estadoAtual.copiarCom(
      textoVisor: texto.substring(0, texto.length - 1),
    );
  }

  @override
  String get descricao => 'Digitar "$digito"';
}
