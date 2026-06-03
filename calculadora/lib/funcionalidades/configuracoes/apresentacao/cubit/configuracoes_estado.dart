/// Estados do Cubit de configurações.
library;

import 'package:calculadora/funcionalidades/configuracoes/dominio/entidades/configuracao_app.dart';
import 'package:equatable/equatable.dart';

sealed class ConfiguracoesEstado extends Equatable {
  const ConfiguracoesEstado();
}

final class ConfiguracoesCarregando extends ConfiguracoesEstado {
  const ConfiguracoesCarregando();
  @override
  List<Object> get props => [];
}

final class ConfiguracoesCarregada extends ConfiguracoesEstado {
  final ConfiguracaoApp configuracao;
  final bool trocandoBanco;

  const ConfiguracoesCarregada({
    required this.configuracao,
    this.trocandoBanco = false,
  });

  @override
  List<Object> get props => [configuracao, trocandoBanco];
}
