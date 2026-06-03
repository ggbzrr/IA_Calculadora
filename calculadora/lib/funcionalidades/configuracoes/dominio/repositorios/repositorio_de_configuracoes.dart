/// Interface do repositório de configurações.
///
/// CAMADA: Domínio — define o CONTRATO sem conhecer a implementação.
///
/// PRINCÍPIO: DIP (Inversão de Dependência)
/// O domínio depende desta interface abstrata.
/// A implementação concreta (SharedPreferences) fica na camada de Dados.
library;

import '../entidades/configuracao_app.dart';

/// Contrato para persistir e recuperar as configurações do app.
abstract class RepositorioDeConfiguracoes {
  /// Carrega as configurações salvas.
  /// Retorna as configurações padrão se não houver nada salvo.
  Future<ConfiguracaoApp> carregar();

  /// Salva as configurações fornecidas.
  Future<void> salvar(ConfiguracaoApp configuracao);
}
