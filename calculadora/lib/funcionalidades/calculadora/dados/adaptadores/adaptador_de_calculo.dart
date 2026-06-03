/// Interface do Adaptador de Calculo.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Adapter                                  ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O Adapter converte a interface de uma classe para outra     ║
/// ║  que o cliente espera. Permite que classes com interfaces    ║
/// ║  incompatíveis trabalhem juntas.                             ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Adaptador de tomada. Seu notebook tem plug de 3 pinos,      ║
/// ║  a tomada é de 2 pinos. O adaptador traduz entre os dois     ║
/// ║  sem modificar nem o notebook nem a instalação elétrica.     ║
/// ║                                                              ║
/// ║  NESTE PROJETO:                                              ║
/// ║  Calculo (entidade do Domínio) ≠ ModeloCalculoIsar           ║
/// ║  Calculo (entidade do Domínio) ≠ Map<String, dynamic>        ║
/// ║                                                              ║
/// ║  O Adapter traduz entre eles:                                ║
/// ║  Calculo ←→ AdaptadorCalculoIsar ←→ ModeloCalculoIsar        ║
/// ║  Calculo ←→ AdaptadorCalculoSQLite ←→ Map<String, dynamic>  ║
/// ║                                                              ║
/// ║  SEM Adapter (conversão espalhada — ruim):                   ║
/// ║    // Dentro do datasource, repetido em vários lugares:      ║
/// ║    final modelo = ModeloCalculoIsar();                       ║
/// ║    modelo.operandoA = calculo.operandoA; // Repetido!        ║
/// ║    modelo.operandoB = calculo.operandoB; // Repetido!        ║
/// ║    modelo.resultado = calculo.resultado; // Repetido!        ║
/// ║                                                              ║
/// ║  COM Adapter (centralizado — bom):                           ║
/// ║    final modelo = adaptador.deEntidade(calculo); // 1 linha! ║
/// ║    final entidade = adaptador.paraEntidade(modelo); // Limpo ║
/// ╚══════════════════════════════════════════════════════════════╝
///
/// CAMADA: Dados.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';

/// Contrato de conversão entre a entidade de domínio [Calculo] e
/// o modelo específico do banco de dados [T].
abstract class AdaptadorDeCalculo<T> {
  /// Converte um modelo do banco para a entidade do Domínio.
  ///
  /// Usado ao LER do banco:
  ///   banco → modelo → [paraEntidade] → entidade → domínio/UI
  Calculo paraEntidade(T modelo);

  /// Converte uma entidade do Domínio para o modelo do banco.
  ///
  /// Usado ao ESCREVER no banco:
  ///   domínio → entidade → [deEntidade] → modelo → banco
  T deEntidade(Calculo entidade);
}
