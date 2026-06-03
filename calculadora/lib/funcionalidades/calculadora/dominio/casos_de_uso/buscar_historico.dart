/// Caso de Uso: Buscar o histórico de cálculos (lista estática).
///
/// CAMADA: Domínio.
/// PRINCÍPIO SRP: faz apenas uma coisa — busca a lista atual do repositório.
library;

import '../entidades/calculo.dart';
import '../repositorios/repositorio_de_calculos.dart';

/// Retorna uma lista snapshot dos cálculos armazenados.
///
/// Use [ObservarHistorico] quando precisar de atualizações em tempo real.
/// Use este caso de uso quando precisar de uma leitura pontual.
class BuscarHistorico {
  final RepositorioDeCalculos _repositorio;

  const BuscarHistorico({required RepositorioDeCalculos repositorio})
      : _repositorio = repositorio;

  Future<List<Calculo>> executar() async {
    return _repositorio.buscarTodos();
  }
}
