/// Adapter que converte entre Calculo (Domínio) e ModeloCalculoIsar (Dados).
///
/// PADRÃO: Adapter — implementação concreta de [AdaptadorDeCalculo].
/// CAMADA: Dados.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/construtores/construtor_de_calculo.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';
import '../modelos/modelo_calculo_isar.dart';
import 'adaptador_de_calculo.dart';

/// Converte entre a entidade [Calculo] do Domínio e [ModeloCalculoIsar] do banco.
class AdaptadorCalculoIsar implements AdaptadorDeCalculo<ModeloCalculoIsar> {
  const AdaptadorCalculoIsar();

  /// Banco → Entidade: converte ModeloCalculoIsar para Calculo.
  ///
  /// Usa o [ConstrutorDeCalculo] (Builder) para criar a entidade,
  /// aproveitando a validação e a legibilidade que o Builder oferece.
  @override
  Calculo paraEntidade(ModeloCalculoIsar modelo) {
    return ConstrutorDeCalculo()
        .comId(modelo.id)
        .comOperandoA(modelo.operandoA)
        .comOperandoB(modelo.operandoB)
        .comOperador(modelo.operador)
        .comResultado(modelo.resultado)
        .comDataHora(modelo.dataHora)
        .construir();
  }

  /// Entidade → Banco: converte Calculo para ModeloCalculoIsar.
  ///
  /// O ModeloCalculoIsar usa 'late' nos campos (mutável), pois o Isar
  /// precisa criar a instância antes de preencher os campos.
  @override
  ModeloCalculoIsar deEntidade(Calculo entidade) {
    final modelo = ModeloCalculoIsar();
    // Se a entidade já tem um ID (atualização), mantemos o mesmo
    if (entidade.id != null) {
      modelo.id = entidade.id!;
    }
    modelo.operandoA = entidade.operandoA;
    modelo.operandoB = entidade.operandoB;
    modelo.operador = entidade.operador;
    modelo.resultado = entidade.resultado;
    modelo.dataHora = entidade.dataHora;
    return modelo;
  }
}
