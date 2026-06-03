/// Implementação do repositório de configurações usando SharedPreferences.
///
/// CAMADA: Dados — implementação concreta da interface do Domínio.
///
/// PADRÃO: Repository — a camada de Domínio (Cubit) chama a interface;
/// esta classe implementa o "como" salvar/carregar.
///
/// SharedPreferences é ideal para configurações simples (chave-valor).
/// Para dados complexos (listas, objetos), usaríamos Isar ou SQLite.
library;

import 'package:shared_preferences/shared_preferences.dart';
import '../../dominio/entidades/configuracao_app.dart';
import '../../dominio/repositorios/repositorio_de_configuracoes.dart';

/// Implementação usando SharedPreferences (armazenamento chave-valor).
class RepositorioDeConfiguracoesImpl implements RepositorioDeConfiguracoes {
  // ─── Chaves usadas no SharedPreferences ───────────────────────
  // Constantes para evitar erros de digitação ao acessar as chaves
  static const _chaveTipoBanco = 'tipo_banco_ativo';
  static const _chaveLogAtivo = 'log_ativo';

  @override
  Future<ConfiguracaoApp> carregar() async {
    // SharedPreferences.getInstance() retorna a instância singleton do sistema
    final prefs = await SharedPreferences.getInstance();

    // Lê o tipo do banco (padrão: 'sqlite' se não houver nada salvo)
    final tipoBancoStr = prefs.getString(_chaveTipoBanco) ?? 'sqlite';

    // Converte a string de volta para o enum
    // Se o valor salvo não corresponder a nenhum enum (improvável),
    // usa SQLite como padrão seguro
    final tipoBanco = TipoBancoDeDados.values.firstWhere(
      (e) => e.name == tipoBancoStr,
      orElse: () => TipoBancoDeDados.sqlite,
    );

    // Lê se o log está ativo (padrão: false)
    final logAtivo = prefs.getBool(_chaveLogAtivo) ?? false;

    return ConfiguracaoApp(
      tipoBancoAtivo: tipoBanco,
      logAtivo: logAtivo,
    );
  }

  @override
  Future<void> salvar(ConfiguracaoApp configuracao) async {
    final prefs = await SharedPreferences.getInstance();

    // Salva o nome do enum como string
    // ex: TipoBancoDeDados.sqlite.name == 'sqlite'
    await prefs.setString(_chaveTipoBanco, configuracao.tipoBancoAtivo.name);
    await prefs.setBool(_chaveLogAtivo, configuracao.logAtivo);
  }
}
