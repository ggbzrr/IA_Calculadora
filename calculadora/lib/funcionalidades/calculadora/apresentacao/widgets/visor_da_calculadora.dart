/// Widget do visor (display) da calculadora.
library;

import 'package:flutter/material.dart';
import 'package:calculadora/nucleo/tema/tema_do_app.dart';

/// Exibe o número atual ou resultado no visor da calculadora.
class VisorDaCalculadora extends StatelessWidget {
  final String textoVisor;
  final String? expressao;
  final bool ehErro;

  const VisorDaCalculadora({
    super.key,
    required this.textoVisor,
    this.expressao,
    this.ehErro = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'visor_calculadora',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: const BoxDecoration(
          color: TemaDoApp.corFundoVisor,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Expressão acima (ex: "10 × 4 =")
            if (expressao != null)
              Text(
                expressao!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

            const SizedBox(height: 4),

            // Valor principal do visor
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                textoVisor,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: ehErro
                          ? TemaDoApp.corErro
                          : TemaDoApp.corTexto,
                      fontSize: ehErro ? 28 : 64,
                    ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
