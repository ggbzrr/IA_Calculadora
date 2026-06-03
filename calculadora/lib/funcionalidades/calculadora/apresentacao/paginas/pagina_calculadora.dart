/// Tela principal da calculadora.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/calculadora_cubit.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/calculadora_estado.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/widgets/teclado_da_calculadora.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/widgets/visor_da_calculadora.dart';

class PaginaCalculadora extends StatelessWidget {
  const PaginaCalculadora({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora'),
        actions: [
          // Botão para abrir o histórico
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Histórico',
            onPressed: () => Navigator.pushNamed(context, '/historico'),
          ),
          // Botão para abrir as configurações
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Configurações',
            onPressed: () => Navigator.pushNamed(context, '/configuracoes'),
          ),
        ],
      ),
      body: Column(
        children: [
          // ─── Visor ──────────────────────────────────────────────
          BlocBuilder<CalculadoraCubit, CalculadoraEstado>(
            builder: (context, estado) {
              return switch (estado) {
                CalculadoraInicial() => const VisorDaCalculadora(
                    textoVisor: '0',
                  ),
                CalculadoraDigitando(:final textoVisor, :final operandoA, :final operador) =>
                  VisorDaCalculadora(
                    textoVisor: textoVisor,
                    expressao: operandoA != null && operador != null
                        ? '${_fmt(operandoA)} $operador'
                        : null,
                  ),
                CalculadoraResultado(:final calculo) => VisorDaCalculadora(
                    textoVisor: _fmt(calculo.resultado),
                    expressao: calculo.expressaoFormatada,
                  ),
                CalculadoraErro(:final mensagem) => VisorDaCalculadora(
                    textoVisor: mensagem,
                    ehErro: true,
                  ),
              };
            },
          ),

          // ─── Teclado ────────────────────────────────────────────
          const Expanded(child: TecladoDaCalculadora()),
        ],
      ),
    );
  }

  String _fmt(double valor) {
    if (valor == valor.truncateToDouble() && !valor.isInfinite) {
      return valor.toInt().toString();
    }
    return valor.toString();
  }
}
