/// Entidade que representa um cálculo realizado pelo usuário.
///
/// CAMADA: Domínio — entidade pura.
/// Não depende de nenhum framework, banco de dados ou pacote externo.
///
/// PRINCÍPIO SOLID — SRP (Responsabilidade Única):
/// Esta classe apenas CARREGA dados. Ela não sabe calcular, não sabe
/// se salvar, não sabe se exibir. Cada responsabilidade pertence
/// a outra classe especializada.
///
/// O que é uma Entidade na Clean Architecture?
/// É um objeto que representa um conceito central do negócio.
/// Neste caso, "um cálculo feito pelo usuário" é o conceito central.
/// A entidade Calculo existe independentemente de banco, UI ou framework.
library;

import 'package:equatable/equatable.dart';

/// Representa um cálculo completo: dois operandos, operador e resultado.
///
/// Extende [Equatable] para que a comparação seja feita por VALOR,
/// não por referência. Dois Calculos com os mesmos campos são iguais.
/// Isso é essencial para os testes e para o BLoC detectar mudanças de estado.
class Calculo extends Equatable {
  /// Identificador único gerado pelo banco de dados.
  /// É nulo antes de ser salvo.
  final int? id;

  /// Primeiro número da operação (ex: o "10" em "10 + 5").
  final double operandoA;

  /// Segundo número da operação (ex: o "5" em "10 + 5").
  final double operandoB;

  /// Símbolo da operação: "+", "-", "×" ou "÷".
  final String operador;

  /// Resultado da operação (ex: 15.0 para "10 + 5").
  final double resultado;

  /// Momento em que o cálculo foi realizado.
  final DateTime dataHora;

  const Calculo({
    this.id,
    required this.operandoA,
    required this.operandoB,
    required this.operador,
    required this.resultado,
    required this.dataHora,
  });

  // ─── Getters de conveniência ────────────────────────────────────

  /// Retorna a expressão formatada para exibição.
  ///
  /// Exemplo: "10 + 5 = 15"
  /// Remove o ".0" de números inteiros para ficar mais limpo.
  String get expressaoFormatada {
    final a = _formatarNumero(operandoA);
    final b = _formatarNumero(operandoB);
    final r = _formatarNumero(resultado);
    return '$a $operador $b = $r';
  }

  /// Formata um double removendo o ".0" quando é número inteiro.
  /// Ex: 5.0 → "5", 3.14 → "3.14"
  String _formatarNumero(double valor) {
    if (valor == valor.truncateToDouble()) {
      return valor.toInt().toString();
    }
    return valor.toString();
  }

  // ─── Equatable ──────────────────────────────────────────────────

  /// Campos usados para comparação de igualdade pelo Equatable.
  /// Dois Calculos são iguais se todos esses campos forem iguais.
  @override
  List<Object?> get props => [
        id,
        operandoA,
        operandoB,
        operador,
        resultado,
        dataHora,
      ];
}
