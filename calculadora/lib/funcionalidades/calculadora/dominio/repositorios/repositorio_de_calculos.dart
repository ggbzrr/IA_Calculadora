/// Interface do repositório de cálculos.
///
/// CAMADA: Domínio — define o CONTRATO sem conhecer a implementação.
///
/// PADRÃO: Repository
/// ─────────────────────────────────────────────────────────────────
/// O Repository é uma "porta de saída" do domínio. Ele define COMO
/// o domínio quer acessar os dados, sem saber ONDE eles estão
/// (Isar, SQLite, API REST, memória, etc.).
///
/// PRINCÍPIO DIP (Inversão de Dependência):
/// - O Domínio define esta INTERFACE (depende da abstração)
/// - A camada de Dados IMPLEMENTA esta interface (depende da mesma abstração)
/// - Nenhuma seta aponta "para fora" do Domínio
///
/// ANALOGIA:
/// Pense numa tomada (interface): ela define que qualquer aparelho
/// pode ser plugado, desde que siga o padrão (dois pinos, 127V).
/// O aparelho não sabe se a energia vem de uma usina hidrelétrica
/// ou solar — ele só precisa que o contrato da tomada seja cumprido.
library;

import '../entidades/calculo.dart';

/// Contrato para persistir e recuperar cálculos.
abstract class RepositorioDeCalculos {
  /// Salva um cálculo no banco ativo. Retorna o ID gerado.
  Future<int> salvar(Calculo calculo);

  /// Retorna todos os cálculos, do mais recente ao mais antigo.
  Future<List<Calculo>> buscarTodos();

  /// Apaga todos os cálculos do banco.
  Future<void> apagarTodos();

  /// Retorna um Stream que emite a lista de cálculos sempre que
  /// o banco é modificado (Observer).
  ///
  /// A implementação Isar usa watch() nativo.
  /// A implementação SQLite usa um StreamController alimentado
  /// manualmente após cada operação de escrita.
  Stream<List<Calculo>> observarTodos();
}
