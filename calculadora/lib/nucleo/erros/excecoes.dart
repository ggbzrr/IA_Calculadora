/// Exceções customizadas do domínio da calculadora.
///
/// CAMADA: Núcleo (compartilhado entre todas as features)
///
/// POR QUE exceções customizadas?
/// Em vez de lançar Exception genérica, criamos tipos específicos.
/// Assim o código que captura a exceção sabe EXATAMENTE o que aconteceu
/// e pode agir de forma adequada (ex: mostrar mensagem específica na UI).
library;

/// Exceção lançada quando o usuário tenta dividir por zero.
///
/// QUANDO USAR: somente na operação de Divisão, quando o segundo
/// operando (divisor) é igual a zero.
class ExcecaoDivisaoPorZero implements Exception {
  final String mensagem;

  const ExcecaoDivisaoPorZero([
    this.mensagem = 'Não é possível dividir por zero.',
  ]);

  @override
  String toString() => 'ExcecaoDivisaoPorZero: $mensagem';
}

/// Exceção lançada quando o resultado ultrapassa os limites do double.
///
/// QUANDO USAR: quando o resultado de uma operação é infinito ou NaN
/// (Not a Number), o que indica overflow numérico.
class ExcecaoOverflow implements Exception {
  final String mensagem;

  const ExcecaoOverflow([
    this.mensagem = 'O resultado é muito grande para ser representado.',
  ]);

  @override
  String toString() => 'ExcecaoOverflow: $mensagem';
}

/// Exceção lançada quando um operador desconhecido é usado.
class ExcecaoOperadorDesconhecido implements Exception {
  final String operador;

  const ExcecaoOperadorDesconhecido(this.operador);

  @override
  String toString() => 'ExcecaoOperadorDesconhecido: "$operador" não é suportado.';
}
