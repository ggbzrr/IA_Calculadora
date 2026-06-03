/// Estados do histórico.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';
import 'package:equatable/equatable.dart';

sealed class HistoricoEstado extends Equatable {
  const HistoricoEstado();
}

final class HistoricoCarregando extends HistoricoEstado {
  const HistoricoCarregando();
  @override
  List<Object> get props => [];
}

final class HistoricoCarregado extends HistoricoEstado {
  final List<Calculo> calculos;
  const HistoricoCarregado(this.calculos);
  @override
  List<Object> get props => [calculos];
}

final class HistoricoVazio extends HistoricoEstado {
  const HistoricoVazio();
  @override
  List<Object> get props => [];
}
