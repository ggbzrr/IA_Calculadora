/// Registro central das operações disponíveis na calculadora.
///
/// PADRÃO: Registry
/// ─────────────────────────────────────────────────────────────────
/// O Registry é um mapa que associa uma chave (símbolo do operador)
/// à implementação correspondente (Strategy).
///
/// Combinado com o Strategy, permite que o sistema busque dinamicamente
/// qual operação usar, apenas com o símbolo como entrada.
///
/// COMO ADICIONAR UMA NOVA OPERAÇÃO:
/// 1. Crie a classe (ex: class PotenciaOperacao implements Operacao {...})
/// 2. Adicione ao mapa: '^': PotenciaOperacao()
/// 3. Pronto! Todo o restante do sistema funciona automaticamente.
///    Não há switch/case para atualizar, não há if/else para modificar.
///
/// CAMADA: Domínio — usa apenas classes do próprio domínio.
library;

import 'divisao.dart';
import 'multiplicacao.dart';
import 'operacao.dart';
import 'operacao_com_log.dart';
import 'soma.dart';
import 'subtracao.dart';

/// Cria o mapa de operações, opcionalmente com logging ativado.
///
/// Quando [comLog] é true, cada operação é envolvida pelo
/// [OperacaoComLog] (Padrão Decorator), adicionando logs sem alterar
/// a lógica de nenhuma operação.
///
/// Quando [comLog] é false, as operações puras são retornadas.
///
/// Exemplo de uso:
///   // Sem log (produção)
///   final operacoes = criarRegistroDeOperacoes();
///
///   // Com log (debug ou configuração do usuário)
///   final operacoes = criarRegistroDeOperacoes(comLog: true);
Map<String, Operacao> criarRegistroDeOperacoes({bool comLog = false}) {
  // As quatro operações básicas
  final operacoesBase = <String, Operacao>{
    '+': const Soma(),
    '-': const Subtracao(),
    '×': const Multiplicacao(),
    '÷': const Divisao(),
  };

  if (!comLog) {
    // Retorna as operações puras
    return operacoesBase;
  }

  // Envolve CADA operação com o Decorator de log.
  // Veja como o Decorator transforma o mapa sem alterar as classes originais:
  return operacoesBase.map(
    (simbolo, operacao) => MapEntry(
      simbolo,
      OperacaoComLog(operacao), // Decorator aplicado aqui
    ),
  );
}
