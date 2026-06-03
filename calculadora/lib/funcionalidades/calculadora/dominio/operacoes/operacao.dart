/// Interface (contrato) que toda operação matemática deve seguir.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Strategy                                 ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O padrão Strategy permite definir uma FAMÍLIA de algoritmos ║
/// ║  (soma, subtração, etc.), encapsular cada um em sua própria  ║
/// ║  classe, e torná-los INTERCAMBIÁVEIS em tempo de execução.   ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Pense num GPS. Você pode escolher a "estratégia" de rota:   ║
/// ║  - Rota mais rápida                                          ║
/// ║  - Rota mais curta                                           ║
/// ║  - Rota sem pedágio                                          ║
/// ║  O GPS (contexto) não muda — só a estratégia de cálculo.     ║
/// ║                                                              ║
/// ║  SEM Strategy (switch/case acoplado — ruim):                 ║
/// ║    switch(operador) {                                        ║
/// ║      case '+': resultado = a + b; // Tudo misturado!         ║
/// ║      case '-': resultado = a - b; // Difícil de testar       ║
/// ║      case '*': resultado = a * b; // Difícil de estender     ║
/// ║    }                                                         ║
/// ║                                                              ║
/// ║  COM Strategy (desacoplado — bom):                           ║
/// ║    final operacao = registroDeOperacoes[operador]!;           ║
/// ║    final resultado = operacao.executar(a, b); // Limpo!       ║
/// ║                                                              ║
/// ║  PRINCÍPIO OPEN/CLOSED na prática:                           ║
/// ║  Para adicionar "raiz quadrada" (√), basta criar a classe    ║
/// ║  RaizQuadrada implements Operacao e registrá-la.             ║
/// ║  NENHUM código existente é modificado.                       ║
/// ╚══════════════════════════════════════════════════════════════╝
///
/// CAMADA: Domínio — interface pura, sem dependências externas.
library;

import 'package:calculadora/nucleo/resultado/resultado.dart';

/// Contrato que toda operação matemática deve implementar.
///
/// abstract: não pode ser instanciada diretamente.
/// Cada operação concreta (Soma, Subtracao, etc.) implementa esta classe.
abstract class Operacao {
  const Operacao();

  /// Executa a operação com os dois operandos fornecidos.
  ///
  /// Retorna [Resultado<double>] — nunca lança exceção diretamente.
  /// - [Sucesso(valor)] quando a operação funciona corretamente
  /// - [Falha(mensagem)] quando há um erro (ex: divisão por zero)
  Resultado<double> executar(double a, double b);

  /// Símbolo visual da operação exibido no visor.
  /// Exemplos: "+", "-", "×", "÷"
  String get simbolo;

  /// Nome legível da operação (usado em logs e testes).
  /// Exemplos: "Soma", "Subtração", "Multiplicação", "Divisão"
  String get nome;
}
