/// Cubit do histórico de cálculos.
///
/// Usa dois padrões combinados:
/// - Observer: se inscreve no Stream do repositório via [ObservarHistorico]
///   e atualiza a UI automaticamente quando o banco muda
/// - Mediator: escuta [CalculoRealizadoEvento] e [BancoDeDadosTrocadoEvento]
///   para reagir a mudanças publicadas por outros Cubits
library;

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/casos_de_uso/limpar_historico.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/casos_de_uso/observar_historico.dart';
import 'package:calculadora/nucleo/eventos/evento_do_app.dart';
import 'package:calculadora/nucleo/eventos/mediador_de_eventos.dart';
import 'historico_estado.dart';

class HistoricoCubit extends Cubit<HistoricoEstado> {
  final ObservarHistorico _observarHistorico;
  final LimparHistorico _limparHistorico;
  final MediadorDeEventos _mediador;

  StreamSubscription<dynamic>? _subscriptionStream;
  Function()? _cancelarInscricaoMediator;

  HistoricoCubit({
    required ObservarHistorico observarHistorico,
    required LimparHistorico limparHistorico,
    required MediadorDeEventos mediador,
  })  : _observarHistorico = observarHistorico,
        _limparHistorico = limparHistorico,
        _mediador = mediador,
        super(const HistoricoCarregando()) {
    _iniciar();
  }

  void _iniciar() {
    // Inscreve no stream reativo do banco (Padrão Observer)
    _subscriptionStream = _observarHistorico.executar().listen((calculos) {
      if (calculos.isEmpty) {
        emit(const HistoricoVazio());
      } else {
        emit(HistoricoCarregado(calculos));
      }
    });

    // Escuta evento de banco trocado (Padrão Mediator)
    // Quando o banco muda, reinicia a subscription no novo banco
    _cancelarInscricaoMediator =
        _mediador.inscrever<BancoDeDadosTrocadoEvento>((_) {
      _subscriptionStream?.cancel();
      _subscriptionStream = _observarHistorico.executar().listen((calculos) {
        if (calculos.isEmpty) {
          emit(const HistoricoVazio());
        } else {
          emit(HistoricoCarregado(calculos));
        }
      });
    });
  }

  Future<void> limpar() async {
    await _limparHistorico.executar();
    _mediador.publicar(const HistoricoLimpoEvento());
  }

  @override
  Future<void> close() {
    _subscriptionStream?.cancel();
    _cancelarInscricaoMediator?.call();
    return super.close();
  }
}
