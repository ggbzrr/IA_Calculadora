/// Caso de Uso: Realizar um cálculo e salvá-lo no histórico.
///
/// CAMADA: Domínio — orquestra as regras de negócio.
///
/// PRINCÍPIO SRP: esta classe faz UMA COISA:
/// coordenar o fluxo "calcular → salvar". Ela não sabe COMO calcular
/// (isso é da Operacao), nem COMO salvar (isso é do Repositório).
///
/// PRINCÍPIO DIP: depende da INTERFACE [RepositorioDeCalculos],
/// não da implementação concreta. Não sabe se o dado vai para Isar ou SQLite.
///
/// PADRÕES USADOS INTERNAMENTE:
/// - Strategy: delega o cálculo para a Operacao correta
/// - Builder: usa [ConstrutorDeCalculo] para criar a entidade
/// - Repository: usa a interface para salvar
///
/// FLUXO:
/// 1. Recebe operandoA, operador, operandoB
/// 2. Busca a estratégia de cálculo no registroDeOperacoes (Strategy)
/// 3. Executa a operação → obtém Resultado<double>
/// 4. Se Sucesso: usa ConstrutorDeCalculo (Builder) para criar entidade
/// 5. Salva no repositório (DIP — não sabe se é Isar ou SQLite)
/// 6. Retorna Resultado<Calculo>
/// 7. Se Falha: retorna a mensagem de erro (ex: "divisão por zero")
library;

import 'package:calculadora/nucleo/resultado/resultado.dart';
import '../construtores/construtor_de_calculo.dart';
import '../entidades/calculo.dart';
import '../operacoes/operacao.dart';
import '../repositorios/repositorio_de_calculos.dart';

/// Caso de uso que executa um cálculo e persiste o resultado.
class RealizarCalculo {
  final RepositorioDeCalculos _repositorio;

  /// Mapa de operações disponíveis (Strategy + Registry).
  /// Injetado para facilitar testes (podemos passar mocks).
  final Map<String, Operacao> _operacoes;

  const RealizarCalculo({
    required RepositorioDeCalculos repositorio,
    required Map<String, Operacao> operacoes,
  }) : _repositorio = repositorio,
       _operacoes = operacoes;

  /// Executa o caso de uso.
  ///
  /// Retorna [Sucesso<Calculo>] se o cálculo foi bem-sucedido e salvo.
  /// Retorna [Falha] com mensagem descritiva se algo deu errado.
  Future<Resultado<Calculo>> executar({
    required double operandoA,
    required String operador,
    required double operandoB,
  }) async {
    // ─── 1. Busca a estratégia (Strategy Pattern) ────────────────
    final operacao = _operacoes[operador];
    if (operacao == null) {
      return Falha('Operador desconhecido: "$operador".');
    }

    // ─── 2. Executa a operação (pode retornar Falha) ─────────────
    final resultadoOperacao = operacao.executar(operandoA, operandoB);

    // ─── 3. Propaga a Falha se a operação falhou ─────────────────
    if (resultadoOperacao is Falha) {
      // Usamos cast para obter o tipo genérico correto
      return Falha<Calculo>((resultadoOperacao as Falha).mensagem);
    }

    final valorResultado = (resultadoOperacao as Sucesso<double>).valor;

    // ─── 4. Constrói a entidade (Builder Pattern) ─────────────────
    final calculo = ConstrutorDeCalculo()
        .comOperandoA(operandoA)
        .comOperandoB(operandoB)
        .comOperador(operador)
        .comResultado(valorResultado)
        .construir(); // Valida os campos e cria o objeto imutável

    // ─── 5. Salva no repositório (DIP — não sabe qual banco) ──────
    await _repositorio.salvar(calculo);

    // ─── 6. Retorna o Calculo completo ───────────────────────────
    return Sucesso(calculo);
  }
}
