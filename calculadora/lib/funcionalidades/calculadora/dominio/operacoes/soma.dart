/// Operação de soma.
///
/// PADRÃO: Strategy — implementação concreta da interface [Operacao].
///
/// CAMADA: Domínio — lógica pura, sem dependências externas.
///
/// PRINCÍPIO SRP: esta classe faz UMA ÚNICA COISA: somar dois números.
/// Ela não sabe como exibir o resultado, não sabe como salvar no banco.
library;

import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'operacao.dart';

/// Implementa a operação de adição (a + b).
class Soma implements Operacao {
  const Soma();

  @override
  Resultado<double> executar(double a, double b) {
    final valor = a + b;

    // Verifica overflow — resultado infinito indica que os números
    // eram grandes demais para o tipo double
    if (valor.isInfinite || valor.isNaN) {
      return const Falha('Erro: resultado muito grande (overflow).');
    }

    return Sucesso(valor);
  }

  @override
  String get simbolo => '+';

  @override
  String get nome => 'Soma';
}
