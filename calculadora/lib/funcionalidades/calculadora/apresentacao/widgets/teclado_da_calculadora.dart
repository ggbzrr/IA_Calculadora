/// Teclado (grid de botões) da calculadora.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/calculadora_cubit.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/calculadora_estado.dart';
import 'botao_da_calculadora.dart';

class TecladoDaCalculadora extends StatelessWidget {
  const TecladoDaCalculadora({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalculadoraCubit, CalculadoraEstado>(
      builder: (context, estado) {
        final cubit = context.read<CalculadoraCubit>();

        // Extrai flags de undo/redo do estado atual
        final podeDesfazer = switch (estado) {
          CalculadoraDigitando(:final podeDesfazer) => podeDesfazer,
          CalculadoraResultado(:final podeDesfazer) => podeDesfazer,
          _ => false,
        };
        final podeRefazer = switch (estado) {
          CalculadoraDigitando(:final podeRefazer) => podeRefazer,
          CalculadoraResultado(:final podeRefazer) => podeRefazer,
          _ => false,
        };

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // ─── Linha 1: Undo, Redo, C, ⌫ ─────────────────────
              _linha([
                BotaoDaCalculadora(
                  rotulo: '↩',
                  tipo: TipoBotao.funcao,
                  semanticsLabel: 'botao_desfazer',
                  aoTocar: podeDesfazer ? cubit.desfazer : null,
                ),
                BotaoDaCalculadora(
                  rotulo: '↪',
                  tipo: TipoBotao.funcao,
                  semanticsLabel: 'botao_refazer',
                  aoTocar: podeRefazer ? cubit.refazer : null,
                ),
                BotaoDaCalculadora(
                  rotulo: 'C',
                  tipo: TipoBotao.funcao,
                  semanticsLabel: 'botao_limpar',
                  aoTocar: cubit.limpar,
                ),
                BotaoDaCalculadora(
                  rotulo: '⌫',
                  tipo: TipoBotao.funcao,
                  semanticsLabel: 'botao_apagar',
                  aoTocar: cubit.apagarUltimo,
                ),
              ]),

              // ─── Linha 2: 7, 8, 9, ÷ ────────────────────────────
              _linha([
                _num('7', cubit), _num('8', cubit), _num('9', cubit),
                BotaoDaCalculadora(
                  rotulo: '÷',
                  tipo: TipoBotao.operacao,
                  semanticsLabel: 'botao_divisao',
                  aoTocar: () => cubit.selecionarOperador('÷'),
                ),
              ]),

              // ─── Linha 3: 4, 5, 6, × ────────────────────────────
              _linha([
                _num('4', cubit), _num('5', cubit), _num('6', cubit),
                BotaoDaCalculadora(
                  rotulo: '×',
                  tipo: TipoBotao.operacao,
                  semanticsLabel: 'botao_multiplicacao',
                  aoTocar: () => cubit.selecionarOperador('×'),
                ),
              ]),

              // ─── Linha 4: 1, 2, 3, - ────────────────────────────
              _linha([
                _num('1', cubit), _num('2', cubit), _num('3', cubit),
                BotaoDaCalculadora(
                  rotulo: '-',
                  tipo: TipoBotao.operacao,
                  semanticsLabel: 'botao_subtracao',
                  aoTocar: () => cubit.selecionarOperador('-'),
                ),
              ]),

              // ─── Linha 5: 0 (largo), ., +, = ────────────────────
              _linha([
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: BotaoDaCalculadora(
                      rotulo: '0',
                      tipo: TipoBotao.numero,
                      semanticsLabel: 'botao_0',
                      largo: true,
                      aoTocar: () => cubit.digitarNumero('0'),
                    ),
                  ),
                ),
                _num('.', cubit),
                BotaoDaCalculadora(
                  rotulo: '+',
                  tipo: TipoBotao.operacao,
                  semanticsLabel: 'botao_soma',
                  aoTocar: () => cubit.selecionarOperador('+'),
                ),
                BotaoDaCalculadora(
                  rotulo: '=',
                  tipo: TipoBotao.igual,
                  semanticsLabel: 'botao_igual',
                  aoTocar: cubit.calcular,
                ),
              ], customLayout: true),
            ],
          ),
        );
      },
    );
  }

  /// Cria uma linha de botões com espaçamento uniforme.
  Widget _linha(List<Widget> botoes, {bool customLayout = false}) {
    if (customLayout) {
      return SizedBox(
        height: 80,
        child: Row(
          children: botoes.map((b) {
            if (b is Expanded) return b;
            return Expanded(child: Padding(padding: const EdgeInsets.all(6), child: b));
          }).toList(),
        ),
      );
    }
    return SizedBox(
      height: 80,
      child: Row(
        children: botoes
            .map((b) => Expanded(
                  child: Padding(padding: const EdgeInsets.all(6), child: b),
                ))
            .toList(),
      ),
    );
  }

  /// Cria um botão numérico padrão.
  Widget _num(String digito, CalculadoraCubit cubit) {
    return BotaoDaCalculadora(
      rotulo: digito,
      tipo: TipoBotao.numero,
      semanticsLabel: 'botao_$digito',
      aoTocar: () => cubit.digitarNumero(digito),
    );
  }
}
