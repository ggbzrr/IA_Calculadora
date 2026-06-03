/// Widget de um botão individual da calculadora.
library;

import 'package:flutter/material.dart';
import 'package:calculadora/nucleo/tema/tema_do_app.dart';

/// Tipos de botão — define a cor de fundo.
enum TipoBotao { numero, operacao, funcao, igual }

/// Botão reutilizável da calculadora com Semantics para testes Appium.
class BotaoDaCalculadora extends StatelessWidget {
  final String rotulo;
  final VoidCallback? aoTocar;
  final TipoBotao tipo;

  /// Se true, o botão ocupa o dobro da largura (ex: botão "0").
  final bool largo;

  /// semanticsLabel usado pelo Appium (accessibility_id).
  final String? semanticsLabel;

  const BotaoDaCalculadora({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    this.tipo = TipoBotao.numero,
    this.largo = false,
    this.semanticsLabel,
  });

  Color get _corFundo {
    switch (tipo) {
      case TipoBotao.numero:
        return TemaDoApp.corBotaoNumero;
      case TipoBotao.operacao:
        return TemaDoApp.corBotaoOperacao;
      case TipoBotao.funcao:
        return TemaDoApp.corBotaoFuncao;
      case TipoBotao.igual:
        return TemaDoApp.corBotaoIgual;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel ?? 'botao_${rotulo.toLowerCase()}',
      button: true,
      child: GestureDetector(
        onTap: aoTocar,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          decoration: BoxDecoration(
            color: aoTocar == null
                ? _corFundo.withValues(alpha: 0.4)
                : _corFundo,
            borderRadius: BorderRadius.circular(50),
          ),
          child: Center(
            child: Text(
              rotulo,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: aoTocar == null
                        ? TemaDoApp.corTextoSecundario
                        : TemaDoApp.corTexto,
                    fontWeight: tipo == TipoBotao.operacao ||
                            tipo == TipoBotao.igual
                        ? FontWeight.w500
                        : FontWeight.w400,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
