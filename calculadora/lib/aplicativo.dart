/// Widget raiz do aplicativo — configura tema, rotas e Cubits globais.
///
/// PADRÃO APLICADO: BLoC/Cubit via MultiBlocProvider
/// Cada BlocProvider cria um Cubit quando a árvore de widgets é montada
/// e o destrói quando é desmontada. Usamos getIt() para obter as
/// instâncias já configuradas com todas as dependências injetadas.
library;

import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/calculadora_cubit.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/cubit/historico_cubit.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/paginas/pagina_calculadora.dart';
import 'package:calculadora/funcionalidades/calculadora/apresentacao/paginas/pagina_historico.dart';
import 'package:calculadora/funcionalidades/configuracoes/apresentacao/cubit/configuracoes_cubit.dart';
import 'package:calculadora/funcionalidades/configuracoes/apresentacao/paginas/pagina_configuracoes.dart';
import 'package:calculadora/nucleo/di/injecao_de_dependencias.dart';
import 'package:calculadora/nucleo/tema/tema_do_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Aplicativo extends StatelessWidget {
  const Aplicativo({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      // Fornece os três Cubits para toda a árvore de widgets.
      // getIt<X>() cria uma nova instância (registerFactory) com todas
      // as dependências já injetadas.
      providers: [
        BlocProvider<CalculadoraCubit>(
          create: (_) => getIt<CalculadoraCubit>(),
        ),
        BlocProvider<HistoricoCubit>(
          create: (_) => getIt<HistoricoCubit>(),
        ),
        BlocProvider<ConfiguracoesCubit>(
          create: (_) => getIt<ConfiguracoesCubit>(),
        ),
      ],
      child: MaterialApp(
        title: 'Calculadora',
        debugShowCheckedModeBanner: false,
        theme: TemaDoApp.tema,

        // ─── Rotas nomeadas ──────────────────────────────────────
        // Cada rota corresponde a uma tela do app.
        // O Navigator.pushNamed(context, '/rota') navega para elas.
        initialRoute: '/',
        routes: {
          '/': (_) => const PaginaCalculadora(),
          '/historico': (_) => const PaginaHistorico(),
          '/configuracoes': (_) => const PaginaConfiguracoes(),
        },
      ),
    );
  }
}
