/// Operação de subtração.
///
/// PADRÃO: Strategy — implementação concreta da interface [Operacao].
/// CAMADA: Domínio — lógica pura.
library;

import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'operacao.dart';

/// Implementa a operação de subtração (a - b).
class Subtracao implements Operacao {
  const Subtracao();

  @override
  Resultado<double> executar(double a, double b) {
    final valor = a - b;

    if (valor.isInfinite || valor.isNaN) {
      return const Falha('Erro: resultado inválido.');
    }

    return Sucesso(valor);
  }

  @override
  String get simbolo => '-';

  @override
  String get nome => 'Subtração';
}
