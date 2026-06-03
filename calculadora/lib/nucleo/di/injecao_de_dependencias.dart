/// Configuração central de injeção de dependências.
///
/// PADRÃO: Service Locator + Dependency Injection
/// ─────────────────────────────────────────────────────────────────
/// GetIt atua como um catálogo central. Na inicialização do app,
/// registramos TUDO aqui. Quando uma classe precisa de algo, pede ao GetIt.
///
/// PRINCÍPIO DIP na prática:
/// Registramos as INTERFACES com as implementações concretas.
/// As classes dependem das interfaces, não das implementações.
library;

import 'package:calculadora/funcionalidades/calculadora/dados/fontes_de_dados/fonte_de_dados_isar.dart';
import 'package:calculadora/funcionalidades/calculadora/dados/fontes_de_dados/fonte_de_dados_local.dart';
import 'package:calculadora/funcionalidades/calculadora/dados/fontes_de_dados/fonte_de_dados_sqlite.dart';
import 'package:calculadora/funcionalidades/calculadora/dados/repositorios/repositorio_de_calculos_impl.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/casos_de_uso/buscar_historico.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/casos_de_uso/limpar_historico.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/casos_de_uso/observar_historico.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/casos_de_uso/realizar_calculo.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/operacoes/operacao.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/operacoes/registro_de_operacoes.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/repositorios/repositorio_de_calculos.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/calculadora_cubit.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/historico_cubit.dart';
import 'package:calculadora/funcionalidades/configuracoes/dados/repositorios/repositorio_de_configuracoes_impl.dart';
import 'package:calculadora/funcionalidades/configuracoes/dominio/entidades/configuracao_app.dart';
import 'package:calculadora/funcionalidades/configuracoes/dominio/repositorios/repositorio_de_configuracoes.dart';
import 'package:calculadora/funcionalidades/configuracoes/apresentacao/cubit/configuracoes_cubit.dart';
import 'package:calculadora/nucleo/eventos/mediador_de_eventos.dart';
import 'package:get_it/get_it.dart';

/// Instância global do GetIt — acessível em todo o app.
final getIt = GetIt.instance;

/// Inicializa e registra todas as dependências do app.
Future<void> configurarDependencias() async {
  // ─── 1. Mediator (singleton único) ──────────────────────────────
  getIt.registerSingleton<MediadorDeEventos>(MediadorDeEventos());

  // ─── 2. Repositório de Configurações ────────────────────────────
  getIt.registerSingleton<RepositorioDeConfiguracoes>(
    RepositorioDeConfiguracoesImpl(),
  );

  // ─── 3. Carrega configurações salvas ────────────────────────────
  final config = await getIt<RepositorioDeConfiguracoes>().carregar();

  // ─── 4. Gerenciador de operações (Strategy + Decorator) ─────────
  getIt.registerSingleton<GerenciadorDeOperacoes>(
    GerenciadorDeOperacoes(comLog: config.logAtivo),
  );

  // ─── 5. Fonte de dados (Isar ou SQLite, conforme config) ─────────
  FonteDeDadosLocal fonteDeDados = _criarFonteDeDados(config.tipoBancoAtivo);
  try {
    await fonteDeDados.inicializar();
  } catch (_) {
    // Schema incompatível ou banco corrompido — fallback para SQLite
    fonteDeDados = FonteDeDadosSQLite();
    await fonteDeDados.inicializar();
    // Persiste SQLite como banco ativo para não repetir o crash
    await getIt<RepositorioDeConfiguracoes>().salvar(
      config.copiarCom(tipoBancoAtivo: TipoBancoDeDados.sqlite),
    );
  }
  getIt.registerSingleton<FonteDeDadosLocal>(fonteDeDados);

  // ─── 6. Gerenciador de banco (responsável pela troca em runtime) ──
  getIt.registerSingleton<GerenciadorDeBanco>(GerenciadorDeBanco());

  // ─── 7. Repositório de Cálculos ──────────────────────────────────
  getIt.registerSingleton<RepositorioDeCalculos>(
    RepositorioDeCalculosImpl(getIt<FonteDeDadosLocal>()),
  );

  // ─── 8. Casos de Uso ─────────────────────────────────────────────
  getIt.registerFactory<RealizarCalculo>(
    () => RealizarCalculo(
      repositorio: getIt(),
      operacoes: getIt<GerenciadorDeOperacoes>().operacoes,
    ),
  );
  getIt.registerFactory<BuscarHistorico>(
    () => BuscarHistorico(repositorio: getIt()),
  );
  getIt.registerFactory<ObservarHistorico>(
    () => ObservarHistorico(repositorio: getIt()),
  );
  getIt.registerFactory<LimparHistorico>(
    () => LimparHistorico(repositorio: getIt()),
  );

  // ─── 9. Cubits ───────────────────────────────────────────────────
  getIt.registerFactory<CalculadoraCubit>(
    () => CalculadoraCubit(
      realizarCalculo: getIt(),
      mediador: getIt(),
    ),
  );
  getIt.registerFactory<HistoricoCubit>(
    () => HistoricoCubit(
      observarHistorico: getIt(),
      limparHistorico: getIt(),
      mediador: getIt(),
    ),
  );
  getIt.registerFactory<ConfiguracoesCubit>(
    () => ConfiguracoesCubit(
      repositorio: getIt(),
      mediador: getIt(),
    ),
  );
}

FonteDeDadosLocal _criarFonteDeDados(TipoBancoDeDados tipo) {
  return switch (tipo) {
    TipoBancoDeDados.isar => FonteDeDadosIsar(),
    TipoBancoDeDados.sqlite => FonteDeDadosSQLite(),
  };
}

// ─── Classes auxiliares de DI ──────────────────────────────────────

/// Gerencia o registro de operações e permite trocar o modo de log.
class GerenciadorDeOperacoes {
  Map<String, Operacao> _operacoes;

  GerenciadorDeOperacoes({bool comLog = false})
      : _operacoes = criarRegistroDeOperacoes(comLog: comLog);

  Map<String, Operacao> get operacoes => _operacoes;

  void atualizar({required bool comLog}) {
    _operacoes = criarRegistroDeOperacoes(comLog: comLog);
  }
}

/// Gerencia a troca de banco de dados em tempo de execução.
class GerenciadorDeBanco {
  /// Fecha o banco atual, abre o novo e re-registra no GetIt.
  Future<void> trocar(TipoBancoDeDados novoTipo) async {
    // Fecha a conexão atual
    await getIt<FonteDeDadosLocal>().fechar();

    // Cria e inicializa o novo datasource
    final novaFonte = _criarFonteDeDados(novoTipo);
    await novaFonte.inicializar();

    // Re-registra no GetIt — unregister + register
    getIt.unregister<FonteDeDadosLocal>();
    getIt.registerSingleton<FonteDeDadosLocal>(novaFonte);

    // Atualiza o repositório com a nova fonte
    getIt.unregister<RepositorioDeCalculos>();
    getIt.registerSingleton<RepositorioDeCalculos>(
      RepositorioDeCalculosImpl(novaFonte),
    );
  }
}
