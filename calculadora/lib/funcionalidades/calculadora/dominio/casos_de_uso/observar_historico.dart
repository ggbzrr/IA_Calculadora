/// Caso de Uso: Observar o histórico de cálculos em tempo real.
///
/// PADRÃO: Observer — retorna um Stream que emite a lista toda vez
/// que o banco sofre uma alteração.
///
/// CAMADA: Domínio.
///
/// DIFERENÇA ENTRE BuscarHistorico e ObservarHistorico:
/// ─────────────────────────────────────────────────────────────────
/// BuscarHistorico → snapshot único (como uma foto)
///   - Chama buscarTodos() uma vez e retorna a lista
///   - Precisa ser chamado manualmente quando houver mudanças
///
/// ObservarHistorico → fluxo contínuo (como uma câmera ao vivo)
///   - Retorna um Stream<List<Calculo>>
///   - A UI recebe a lista atualizada AUTOMATICAMENTE quando o banco muda
///   - Não precisa de chamadas manuais de refresh
library;

import '../entidades/calculo.dart';
import '../repositorios/repositorio_de_calculos.dart';

/// Retorna um Stream que emite a lista de cálculos atualizada
/// sempre que o banco é modificado.
class ObservarHistorico {
  final RepositorioDeCalculos _repositorio;

  const ObservarHistorico({required RepositorioDeCalculos repositorio})
      : _repositorio = repositorio;

  /// Retorna o stream do repositório.
  ///
  /// O Cubit que usa este caso de uso deve:
  /// 1. Fazer subscribe (listen) ao stream no construtor
  /// 2. Cancelar a subscription no close() para evitar vazamento de memória
  Stream<List<Calculo>> executar() {
    return _repositorio.observarTodos();
  }
}
