/// Entidade que representa as configurações do aplicativo.
///
/// CAMADA: Domínio — entidade pura, sem dependências externas.
///
/// PRINCÍPIO: Open/Closed — a enum TipoBancoDeDados pode crescer
/// (ex: adicionar 'nuvem') sem alterar o código existente.
library;

import 'package:equatable/equatable.dart';

/// Define os tipos de banco de dados suportados pelo aplicativo.
///
/// Cada valor representa uma implementação concreta de [FonteDeDadosLocal].
/// A troca em tempo de execução é gerenciada pelo [GerenciadorDeBanco].
enum TipoBancoDeDados {
  /// Banco NoSQL orientado a objetos.
  /// Mais rápido para leitura, suporte nativo a streams (Observer).
  isar,

  /// Banco SQL relacional, o mais usado do mundo.
  /// Usa comandos SQL: CREATE TABLE, INSERT, SELECT, DELETE.
  sqlite,
}

/// Configurações globais do aplicativo.
///
/// Atualmente contém apenas a escolha do banco de dados,
/// mas foi projetada para crescer sem quebrar o código existente
/// (princípio Open/Closed).
///
/// Extende [Equatable] para que duas instâncias com os mesmos valores
/// sejam consideradas iguais (útil nos testes e no Cubit).
class ConfiguracaoApp extends Equatable {
  /// O tipo de banco de dados atualmente ativo.
  final TipoBancoDeDados tipoBancoAtivo;

  /// Se o log de operações está habilitado (Padrão Decorator).
  ///
  /// Quando true, as operações são envolvidas por [OperacaoComLog],
  /// que registra cada cálculo no console.
  final bool logAtivo;

  const ConfiguracaoApp({
    this.tipoBancoAtivo = TipoBancoDeDados.sqlite,
    this.logAtivo = false,
  });

  /// Cria uma cópia com campos alterados (imutabilidade).
  ConfiguracaoApp copiarCom({
    TipoBancoDeDados? tipoBancoAtivo,
    bool? logAtivo,
  }) {
    return ConfiguracaoApp(
      tipoBancoAtivo: tipoBancoAtivo ?? this.tipoBancoAtivo,
      logAtivo: logAtivo ?? this.logAtivo,
    );
  }

  @override
  List<Object> get props => [tipoBancoAtivo, logAtivo];
}
