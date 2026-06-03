/// Tela do histórico de cálculos — atualiza em tempo real via Observer.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/historico_cubit.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/historico_estado.dart';
import 'package:calculadora/nucleo/tema/tema_do_app.dart';
import 'package:intl/intl.dart';

class PaginaHistorico extends StatelessWidget {
  const PaginaHistorico({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico'),
        actions: [
          BlocBuilder<HistoricoCubit, HistoricoEstado>(
            builder: (context, estado) {
              // Botão limpar — só habilitado quando há cálculos
              final temCalculos = estado is HistoricoCarregado;
              return IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Limpar histórico',
                onPressed: temCalculos
                    ? () => _confirmarLimpeza(context)
                    : null,
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<HistoricoCubit, HistoricoEstado>(
        builder: (context, estado) {
          return switch (estado) {
            HistoricoCarregando() => const Center(
                child: CircularProgressIndicator(),
              ),
            HistoricoVazio() => const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calculate_outlined,
                        size: 64, color: TemaDoApp.corTextoSecundario),
                    SizedBox(height: 16),
                    Text(
                      'Nenhum cálculo ainda.',
                      style: TextStyle(color: TemaDoApp.corTextoSecundario),
                    ),
                  ],
                ),
              ),
            HistoricoCarregado(:final calculos) => Column(
                children: [
                  // Indicador visual do Padrão Observer
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    color: TemaDoApp.corSucesso.withValues(alpha: 0.15),
                    child: const Row(
                      children: [
                        Icon(Icons.circle,
                            size: 10, color: TemaDoApp.corSucesso),
                        SizedBox(width: 8),
                        Text(
                          'Atualização em tempo real',
                          style: TextStyle(
                              fontSize: 13, color: TemaDoApp.corSucesso),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      itemCount: calculos.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final c = calculos[i];
                        return ListTile(
                          title: Text(
                            c.expressaoFormatada,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          subtitle: Text(
                            DateFormat('dd/MM/yyyy HH:mm').format(c.dataHora),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          trailing: Text(
                            c.operador,
                            style: const TextStyle(
                              color: TemaDoApp.corDestaque,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
          };
        },
      ),
    );
  }

  void _confirmarLimpeza(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Limpar histórico'),
        content: const Text(
            'Deseja apagar todos os cálculos do histórico?\nEsta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<HistoricoCubit>().limpar();
              Navigator.pop(context);
            },
            child: const Text(
              'Limpar',
              style: TextStyle(color: TemaDoApp.corErro),
            ),
          ),
        ],
      ),
    );
  }
}
