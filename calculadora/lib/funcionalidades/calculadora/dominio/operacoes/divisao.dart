/// Operação de divisão com tratamento de erro para divisor zero.
///
/// PADRÃO: Strategy — implementação concreta da interface [Operacao].
/// CAMADA: Domínio — lógica de negócio pura.
///
/// POR QUE a validação fica AQUI e não no Cubit ou na UI?
/// Porque "não dividir por zero" é uma REGRA DE NEGÓCIO matemática,
/// não uma regra de interface. Se amanhã usarmos este motor de cálculo
/// numa API REST ou num terminal, a validação continuaria funcionando.
///
/// PRINCÍPIO: Fail Fast — detectamos e reportamos o erro imediatamente,
/// sem tentar calcular e propagar um valor inválido (Infinity).
library;

import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'operacao.dart';

/// Implementa a operação de divisão (a ÷ b).
///
/// Retorna [Falha] quando:
/// - [b] == 0 (divisão por zero)
/// - O resultado é infinito ou NaN (overflow)
class Divisao implements Operacao {
  const Divisao();

  @override
  Resultado<double> executar(double a, double b) {
    // ─── Validação: Fail Fast ────────────────────────────────────
    // Verificamos ANTES de calcular para evitar propagar um Infinity
    if (b == 0) {
      // Retorna Falha — nunca lança exceção aqui.
      // A camada de apresentação (Cubit/Widget) tratará a Falha.
      return const Falha('Erro: divisão por zero.');
    }

    final valor = a / b;

    // Checagem extra: double pode produzir Infinity em casos extremos
    // (ex: double.maxFinite / double.minPositive)
    if (valor.isInfinite || valor.isNaN) {
      return const Falha('Erro: resultado inválido (overflow).');
    }

    return Sucesso(valor);
  }

  @override
  String get simbolo => '÷';

  @override
  String get nome => 'Divisão';
}
