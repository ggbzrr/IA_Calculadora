/// Cubit de configurações.
///
/// Gerencia a troca de banco de dados em tempo de execução.
/// Publica [BancoDeDadosTrocadoEvento] via Mediator após a troca.
library;

import 'package:bloc/bloc.dart';
import 'package:calculadora/funcionalidades/configuracoes/dominio/entidades/configuracao_app.dart';
import 'package:calculadora/funcionalidades/configuracoes/dominio/repositorios/repositorio_de_configuracoes.dart';
import 'package:calculadora/nucleo/di/injecao_de_dependencias.dart';
import 'package:calculadora/nucleo/eventos/evento_do_app.dart';
import 'package:calculadora/nucleo/eventos/mediador_de_eventos.dart';
import 'configuracoes_estado.dart';

class ConfiguracoesCubit extends Cubit<ConfiguracoesEstado> {
  final RepositorioDeConfiguracoes _repositorio;
  final MediadorDeEventos _mediador;

  ConfiguracoesCubit({
    required RepositorioDeConfiguracoes repositorio,
    required MediadorDeEventos mediador,
  })  : _repositorio = repositorio,
        _mediador = mediador,
        super(const ConfiguracoesCarregando()) {
    carregar();
  }

  Future<void> carregar() async {
    final config = await _repositorio.carregar();
    emit(ConfiguracoesCarregada(configuracao: config));
  }

  /// Troca o banco de dados em tempo de execução.
  ///
  /// FLUXO:
  /// 1. Emite estado de "trocando" (mostra loading na UI)
  /// 2. Salva a nova configuração
  /// 3. Chama o GerenciadorDeBanco para fechar o banco atual e abrir o novo
  /// 4. Re-registra no GetIt
  /// 5. Publica BancoDeDadosTrocadoEvento via Mediator
  /// 6. Emite estado atualizado
  Future<void> trocarBanco(TipoBancoDeDados novoTipo) async {
    final estadoAtual = state;
    if (estadoAtual is! ConfiguracoesCarregada) return;
    if (estadoAtual.configuracao.tipoBancoAtivo == novoTipo) return;

    emit(ConfiguracoesCarregada(
      configuracao: estadoAtual.configuracao,
      trocandoBanco: true,
    ));

    final novaConfig = estadoAtual.configuracao.copiarCom(tipoBancoAtivo: novoTipo);
    await _repositorio.salvar(novaConfig);

    // Troca o datasource no container de DI
    await getIt<GerenciadorDeBanco>().trocar(novoTipo);

    // Avisa os outros Cubits via Mediator (ex: HistoricoCubit reinicia o stream)
    _mediador.publicar(BancoDeDadosTrocadoEvento(novoTipo: novoTipo));

    emit(ConfiguracoesCarregada(configuracao: novaConfig));
  }

  /// Liga/desliga o log de operações (Padrão Decorator).
  Future<void> alternarLog({required bool ativo}) async {
    final estadoAtual = state;
    if (estadoAtual is! ConfiguracoesCarregada) return;

    final novaConfig = estadoAtual.configuracao.copiarCom(logAtivo: ativo);
    await _repositorio.salvar(novaConfig);

    // Atualiza o registro de operações no GetIt
    getIt<GerenciadorDeOperacoes>().atualizar(comLog: ativo);

    emit(ConfiguracoesCarregada(configuracao: novaConfig));
  }
}
