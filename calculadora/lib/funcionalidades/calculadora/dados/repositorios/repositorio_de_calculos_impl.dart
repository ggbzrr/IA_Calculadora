/// Implementação do repositório de cálculos.
///
/// PADRÃO: Repository — implementação concreta da interface do Domínio.
/// CAMADA: Dados.
///
/// Esta classe conecta o Domínio à FonteDeDadosLocal.
/// Ela implementa a interface [RepositorioDeCalculos] definida no Domínio,
/// delegando todas as operações para a [FonteDeDadosLocal] injetada.
///
/// PRINCÍPIO DIP na prática:
///   Domínio define: RepositorioDeCalculos (interface)
///   Dados implementa: RepositorioDeCalculosImpl (concreta)
///   A injeção de dependência (GetIt) conecta os dois.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/repositorios/repositorio_de_calculos.dart';
import '../fontes_de_dados/fonte_de_dados_local.dart';

class RepositorioDeCalculosImpl implements RepositorioDeCalculos {
  final FonteDeDadosLocal _fonteDeDados;

  const RepositorioDeCalculosImpl(this._fonteDeDados);

  @override
  Future<int> salvar(Calculo calculo) =>
      _fonteDeDados.inserirCalculo(calculo);

  @override
  Future<List<Calculo>> buscarTodos() =>
      _fonteDeDados.buscarTodosCalculos();

  @override
  Future<void> apagarTodos() =>
      _fonteDeDados.apagarTodosCalculos();

  @override
  Stream<List<Calculo>> observarTodos() =>
      _fonteDeDados.observarTodosCalculos();
}
