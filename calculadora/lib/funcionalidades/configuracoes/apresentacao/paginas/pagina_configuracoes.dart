/// Tela de configurações do aplicativo.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calculadora/funcionalidades/configuracoes/apresentacao/cubit/configuracoes_cubit.dart';
import 'package:calculadora/funcionalidades/configuracoes/apresentacao/cubit/configuracoes_estado.dart';
import 'package:calculadora/funcionalidades/configuracoes/dominio/entidades/configuracao_app.dart';
import 'package:calculadora/nucleo/tema/tema_do_app.dart';

class PaginaConfiguracoes extends StatelessWidget {
  const PaginaConfiguracoes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: BlocBuilder<ConfiguracoesCubit, ConfiguracoesEstado>(
        builder: (context, estado) {
          if (estado is ConfiguracoesCarregando) {
            return const Center(child: CircularProgressIndicator());
          }

          final config = (estado as ConfiguracoesCarregada).configuracao;
          final trocando = estado.trocandoBanco;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ─── Banco de Dados ──────────────────────────────────
              const Text(
                'Banco de Dados',
                style: TextStyle(
                  fontSize: 13,
                  color: TemaDoApp.corTextoSecundario,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),

              if (trocando)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('Trocando banco de dados...'),
                      ],
                    ),
                  ),
                )
              else ...[
                _CartaoBanco(
                  titulo: 'Isar Database',
                  descricao:
                      'NoSQL orientado a objetos.\nMais rápido para leitura. Streams nativos (Observer).',
                  selecionado:
                      config.tipoBancoAtivo == TipoBancoDeDados.isar,
                  aoSelecionar: () => context
                      .read<ConfiguracoesCubit>()
                      .trocarBanco(TipoBancoDeDados.isar),
                ),
                const SizedBox(height: 8),
                _CartaoBanco(
                  titulo: 'SQLite',
                  descricao:
                      'SQL relacional. O mais usado do mundo.\nUsa CREATE TABLE, INSERT, SELECT.',
                  selecionado:
                      config.tipoBancoAtivo == TipoBancoDeDados.sqlite,
                  aoSelecionar: () => context
                      .read<ConfiguracoesCubit>()
                      .trocarBanco(TipoBancoDeDados.sqlite),
                ),
              ],

              // Aviso sobre dados não migrados
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: TemaDoApp.corDestaque.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: TemaDoApp.corDestaque.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: TemaDoApp.corDestaque, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ao trocar o banco, o histórico anterior fica no banco antigo. '
                        'Os dados não são migrados automaticamente (proposital — '
                        'permite comparar os dois bancos).',
                        style: TextStyle(
                            fontSize: 13,
                            color: TemaDoApp.corTextoSecundario),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ─── Depuração ───────────────────────────────────────
              const Text(
                'Depuração',
                style: TextStyle(
                  fontSize: 13,
                  color: TemaDoApp.corTextoSecundario,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              _CartaoSwitch(
                titulo: 'Log de operações',
                subtitulo:
                    'Registra cada cálculo no console.\n(Padrão Decorator — OperacaoComLog)',
                valor: config.logAtivo,
                aoAlternar: (ativo) => context
                    .read<ConfiguracoesCubit>()
                    .alternarLog(ativo: ativo),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartaoBanco extends StatelessWidget {
  final String titulo;
  final String descricao;
  final bool selecionado;
  final VoidCallback aoSelecionar;

  const _CartaoBanco({
    required this.titulo,
    required this.descricao,
    required this.selecionado,
    required this.aoSelecionar,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: aoSelecionar,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selecionado
              ? TemaDoApp.corDestaque.withValues(alpha: 0.15)
              : TemaDoApp.corFundoVisor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selecionado
                ? TemaDoApp.corDestaque
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selecionado
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selecionado
                  ? TemaDoApp.corDestaque
                  : TemaDoApp.corTextoSecundario,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: selecionado
                          ? TemaDoApp.corTexto
                          : TemaDoApp.corTextoSecundario,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    descricao,
                    style: const TextStyle(
                        fontSize: 13, color: TemaDoApp.corTextoSecundario),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartaoSwitch extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final bool valor;
  final ValueChanged<bool> aoAlternar;

  const _CartaoSwitch({
    required this.titulo,
    required this.subtitulo,
    required this.valor,
    required this.aoAlternar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TemaDoApp.corFundoVisor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  subtitulo,
                  style: const TextStyle(
                      fontSize: 13, color: TemaDoApp.corTextoSecundario),
                ),
              ],
            ),
          ),
          Switch(
            value: valor,
            activeColor: TemaDoApp.corDestaque,
            onChanged: aoAlternar,
          ),
        ],
      ),
    );
  }
}
