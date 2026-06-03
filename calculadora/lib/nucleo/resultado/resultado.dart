/// Classe que representa o resultado de uma operação que pode falhar.
///
/// PADRÃO: Result / Either
/// ────────────────────────────────────────────────────────────────
/// Este padrão substitui o uso de exceções (try/catch) para controlar
/// o fluxo do programa. Em vez de lançar uma exceção e capturá-la
/// em outro lugar, a função retorna um objeto que é EXPLICITAMENTE
/// ou um Sucesso<T> ou uma Falha.
///
/// POR QUE evitar exceções para controle de fluxo?
///
/// COM exceções (fluxo implícito — difícil de rastrear):
///   try {
///     final r = divisao.executar(10, 0); // Pode lançar exceção!
///     mostrarResultado(r);
///   } catch (e) {
///     mostrarErro(e); // Precisa lembrar de capturar em TODOS os lugares
///   }
///
/// COM Resultado (fluxo explícito — seguro e rastreável):
///   final r = divisao.executar(10, 0); // NUNCA lança exceção
///   switch (r) {
///     case Sucesso(valor: final v): mostrarResultado(v);
///     case Falha(mensagem: final m): mostrarErro(m);
///   }
///   // O compilador Dart nos FORÇA a tratar ambos os casos!
///
/// CAMADA: Núcleo — usado em todas as camadas do projeto.
library;

/// Classe base selada (sealed) — só pode ser Sucesso ou Falha.
///
/// sealed class garante exaustividade: em um switch/when, o Dart
/// nos avisa se não tratamos todos os casos possíveis.
sealed class Resultado<T> {
  const Resultado();
}

/// Representa uma operação bem-sucedida com um valor de retorno.
///
/// Exemplo de uso:
///   return Sucesso(42.0); // A soma de 40 + 2
final class Sucesso<T> extends Resultado<T> {
  /// O valor resultante da operação bem-sucedida.
  final T valor;

  const Sucesso(this.valor);

  @override
  String toString() => 'Sucesso($valor)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Sucesso<T> && valor == other.valor;

  @override
  int get hashCode => valor.hashCode;
}

/// Representa uma operação que falhou, com uma mensagem explicativa.
///
/// Exemplo de uso:
///   return Falha('Erro: divisão por zero');
final class Falha<T> extends Resultado<T> {
  /// Mensagem descritiva do erro (exibida ao usuário ou usada em testes).
  final String mensagem;

  const Falha(this.mensagem);

  @override
  String toString() => 'Falha($mensagem)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Falha && mensagem == other.mensagem;

  @override
  int get hashCode => mensagem.hashCode;
}
