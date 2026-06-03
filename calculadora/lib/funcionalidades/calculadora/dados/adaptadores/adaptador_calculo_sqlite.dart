/// Adapter que converte entre Calculo (Domínio) e Map<String,dynamic> (SQLite).
///
/// PADRÃO: Adapter — implementação concreta de [AdaptadorDeCalculo].
/// CAMADA: Dados.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/construtores/construtor_de_calculo.dart';
import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';
import 'adaptador_de_calculo.dart';

/// Converte entre a entidade [Calculo] e o Map do SQLite.
class AdaptadorCalculoSQLite
    implements AdaptadorDeCalculo<Map<String, dynamic>> {
  const AdaptadorCalculoSQLite();

  @override
  Calculo paraEntidade(Map<String, dynamic> mapa) {
    return ConstrutorDeCalculo()
        .comId(mapa['id'] as int)
        .comOperandoA((mapa['operando_a'] as num).toDouble())
        .comOperandoB((mapa['operando_b'] as num).toDouble())
        .comOperador(mapa['operador'] as String)
        .comResultado((mapa['resultado'] as num).toDouble())
        .comDataHora(DateTime.parse(mapa['data_hora'] as String))
        .construir();
  }

  @override
  Map<String, dynamic> deEntidade(Calculo entidade) {
    return {
      'operando_a': entidade.operandoA,
      'operando_b': entidade.operandoB,
      'operador': entidade.operador,
      'resultado': entidade.resultado,
      'data_hora': entidade.dataHora.toIso8601String(),
    };
  }
}
