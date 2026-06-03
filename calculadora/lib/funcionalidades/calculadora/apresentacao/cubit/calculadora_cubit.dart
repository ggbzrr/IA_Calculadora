/// Cubit da calculadora — gerencia o estado da tela principal.
///
/// PADRÃO: BLoC/Cubit
/// ─────────────────────────────────────────────────────────────────
/// O Cubit recebe AÇÕES (métodos públicos) e emite ESTADOS imutáveis.
/// A UI escuta os estados e se reconstrói automaticamente.
///
/// Fluxo: Usuário toca botão → Cubit processa → emite Estado → UI reage
///
/// PADRÕES INTERNOS USADOS:
/// - Command: cada ação do usuário (digitar, operador, igual, limpar)
///   é encapsulada como um ComandoCalculadora, permitindo undo/redo
/// - Mediator: ao calcular com sucesso, publica CalculoRealizadoEvento
///   para que outros Cubits (HistoricoCubit) possam reagir
library;

import 'package:bloc/bloc.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/casos_de_uso/realizar_calculo.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/comandos/comando_digitar.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/comandos/comando_escolher_operador.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/comandos/comando_limpar.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/comandos/estado_do_visor.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/comandos/historico_de_comandos.dart';
import 'package:calculadora/nucleo/eventos/evento_do_app.dart';
import 'package:calculadora/nucleo/eventos/mediador_de_eventos.dart';
import 'package:calculadora/nucleo/resultado/resultado.dart';
import 'calculadora_estado.dart';

class CalculadoraCubit extends Cubit<CalculadoraEstado> {
  final RealizarCalculo _realizarCalculo;
  final MediadorDeEventos _mediador;

  /// Histórico de comandos para undo/redo (Padrão Command).
  final _historico = HistoricoDeComandos();

  /// Estado interno do visor — gerenciado pelos Comandos.
  EstadoDoVisor _visor = EstadoDoVisor.inicial;

  CalculadoraCubit({
    required RealizarCalculo realizarCalculo,
    required MediadorDeEventos mediador,
  })  : _realizarCalculo = realizarCalculo,
        _mediador = mediador,
        super(const CalculadoraInicial());

  // ─── Ações do usuário ──────────────────────────────────────────

  /// Usuário digitou um número ou ponto decimal.
  void digitarNumero(String digito) {
    final cmd = ComandoDigitar(digito);
    _visor = _historico.executar(cmd, _visor);
    _emitirDigitando();
  }

  /// Usuário selecionou um operador (+, -, ×, ÷).
  void selecionarOperador(String operador) {
    final cmd = ComandoEscolherOperador(operador);
    _visor = _historico.executar(cmd, _visor);
    _emitirDigitando();
  }

  /// Usuário tocou em "=" — executa o cálculo.
  Future<void> calcular() async {
    // Precisa ter operandoA e operador definidos
    if (_visor.operandoA == null || _visor.operador == null) return;

    final operandoB = double.tryParse(_visor.textoVisor) ?? 0.0;

    final resultado = await _realizarCalculo.executar(
      operandoA: _visor.operandoA!,
      operador: _visor.operador!,
      operandoB: operandoB,
    );

    switch (resultado) {
      case Sucesso(:final valor):
        // Publica o evento para o HistoricoCubit (Padrão Mediator)
        _mediador.publicar(
          CalculoRealizadoEvento(resultado: valor.resultado),
        );

        // Reseta o visor com o resultado (pronto para próxima operação)
        _visor = EstadoDoVisor(
          textoVisor: _formatarResultado(valor.resultado),
          operandoA: valor.resultado,
        );
        _historico.limpar();

        emit(CalculadoraResultado(
          calculo: valor,
          podeDesfazer: false,
          podeRefazer: false,
        ));

      case Falha(:final mensagem):
        _visor = EstadoDoVisor.inicial;
        _historico.limpar();
        emit(CalculadoraErro(mensagem: mensagem));
    }
  }

  /// Usuário tocou em "C" — limpa tudo.
  void limpar() {
    final cmd = ComandoLimpar();
    _visor = _historico.executar(cmd, _visor);
    _emitirDigitando();
  }

  /// Usuário tocou em "⌫" — apaga o último dígito.
  void apagarUltimo() {
    final cmd = ComandoApagarUltimo();
    _visor = _historico.executar(cmd, _visor);
    _emitirDigitando();
  }

  /// Desfaz a última ação (botão ↩).
  void desfazer() {
    _visor = _historico.desfazer(_visor);
    _emitirDigitando();
  }

  /// Refaz a última ação desfeita (botão ↪).
  void refazer() {
    _visor = _historico.refazer(_visor);
    _emitirDigitando();
  }

  // ─── Helpers privados ──────────────────────────────────────────

  void _emitirDigitando() {
    emit(CalculadoraDigitando(
      textoVisor: _visor.textoVisor,
      operandoA: _visor.operandoA,
      operador: _visor.operador,
      aguardandoOperandoB: _visor.aguardandoOperandoB,
      podeDesfazer: _historico.podeDesfazer,
      podeRefazer: _historico.podeRefazer,
    ));
  }

  String _formatarResultado(double valor) {
    if (valor == valor.truncateToDouble() && !valor.isInfinite) {
      return valor.toInt().toString();
    }
    return valor.toString();
  }
}
