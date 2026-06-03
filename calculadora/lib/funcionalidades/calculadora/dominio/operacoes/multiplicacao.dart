/// Operação de multiplicação.
///
/// PADRÃO: Strategy — implementação concreta da interface [Operacao].
/// CAMADA: Domínio — lógica pura.
library;

import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'operacao.dart';

/// Implementa a operação de multiplicação (a × b).
class Multiplicacao implements Operacao {
  const Multiplicacao();

  @override
  Resultado<double> executar(double a, double b) {
    final valor = a * b;

    if (valor.isInfinite || valor.isNaN) {
      return const Falha('Erro: resultado muito grande (overflow).');
    }

    return Sucesso(valor);
  }

  @override
  String get simbolo => '×';

  @override
  String get nome => 'Multiplicação';
}
