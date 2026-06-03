/// Caso de Uso: Limpar todo o histórico de cálculos.
///
/// CAMADA: Domínio.
/// PRINCÍPIO SRP: faz apenas uma coisa — apaga todos os registros.
library;

import '../repositorios/repositorio_de_calculos.dart';

/// Apaga todos os cálculos do banco ativo.
class LimparHistorico {
  final RepositorioDeCalculos _repositorio;

  const LimparHistorico({required RepositorioDeCalculos repositorio})
      : _repositorio = repositorio;

  Future<void> executar() async {
    await _repositorio.apagarTodos();
  }
}
