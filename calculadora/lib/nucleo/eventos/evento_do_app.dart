/// Eventos que circulam pelo aplicativo via Mediador.
///
/// PADRÃO: Observer + Mediator
/// ────────────────────────────────────────────────────────────────
/// Esta classe base define o "contrato" de todos os eventos do app.
/// Qualquer objeto pode publicar ou se inscrever para receber eventos,
/// sem que as partes se conheçam diretamente.
///
/// CAMADA: Núcleo — compartilhado entre todas as features.
library;

import 'package:calculadora/funcionalidades/configuracoes/dominio/entidades/configuracao_app.dart';

/// Classe base para todos os eventos do aplicativo.
///
/// É abstrata para que nenhum código possa instanciar um evento genérico —
/// apenas os eventos concretos abaixo podem ser criados.
abstract class EventoDoApp {
  const EventoDoApp();
}

/// Evento publicado quando um cálculo é realizado com sucesso.
///
/// QUEM PUBLICA: CalculadoraCubit (após executar RealizarCalculo)
/// QUEM ESCUTA:  HistoricoCubit (para atualizar a lista)
class CalculoRealizadoEvento extends EventoDoApp {
  /// O resultado do cálculo que acabou de ser feito.
  final double resultado;

  const CalculoRealizadoEvento({required this.resultado});
}

/// Evento publicado quando o histórico é limpo pelo usuário.
///
/// QUEM PUBLICA: HistoricoCubit (após executar LimparHistorico)
/// QUEM ESCUTA:  CalculadoraCubit (se precisar reagir no futuro)
class HistoricoLimpoEvento extends EventoDoApp {
  const HistoricoLimpoEvento();
}

/// Evento publicado quando o usuário troca o banco de dados.
///
/// QUEM PUBLICA: ConfiguracoesCubit (após trocar o banco)
/// QUEM ESCUTA:  HistoricoCubit (para recarregar do novo banco)
class BancoDeDadosTrocadoEvento extends EventoDoApp {
  /// O novo tipo de banco que está ativo.
  final TipoBancoDeDados novoTipo;

  const BancoDeDadosTrocadoEvento({required this.novoTipo});
}
