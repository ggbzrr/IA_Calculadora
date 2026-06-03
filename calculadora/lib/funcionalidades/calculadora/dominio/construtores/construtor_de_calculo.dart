/// Construtor fluente para criar objetos Calculo.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Builder                                  ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O Builder separa a CONSTRUÇÃO de um objeto complexo da sua  ║
/// ║  REPRESENTAÇÃO final. Permite construir passo a passo,       ║
/// ║  de forma legível, com validação centralizada no final.      ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Pense em montar um sanduíche no Subway. Você não recebe     ║
/// ║  tudo pronto — vai escolhendo passo a passo:                 ║
/// ║  pão → proteína → queijo → vegetais → molho → pronto!       ║
/// ║                                                              ║
/// ║  SEM Builder (construtor longo e ilegível):                  ║
/// ║    final c = Calculo(null, 10, 5, '+', 15, DateTime.now());  ║
/// ║    // O que é 10? O que é 5? Qual é o resultado? Confuso!    ║
/// ║                                                              ║
/// ║  COM Builder (autodocumentado):                              ║
/// ║    final c = ConstrutorDeCalculo()                           ║
/// ║      .comOperandoA(10)                                       ║
/// ║      .comOperandoB(5)                                        ║
/// ║      .comOperador('+')                                       ║
/// ║      .comResultado(15)                                       ║
/// ║      .construir(); // Valida e cria o objeto final           ║
/// ║                                                              ║
/// ║  BENEFÍCIOS:                                                 ║
/// ║  1. Código autodocumentado — cada campo tem nome explícito   ║
/// ║  2. Validação centralizada no construir()                    ║
/// ║  3. Campos opcionais ficam claros (não precisa passar null)  ║
/// ║  4. O objeto Calculo final é imutável                        ║
/// ╚══════════════════════════════════════════════════════════════╝
///
/// CAMADA: Domínio — sem dependências externas.
library;

import '../entidades/calculo.dart';

/// Construtor fluente para [Calculo].
///
/// Cada método retorna [this] (o próprio construtor), permitindo
/// encadear as chamadas: .comOperandoA(10).comOperandoB(5)...
class ConstrutorDeCalculo {
  // Campos privados que serão validados no construir()
  int? _id;
  double? _operandoA;
  double? _operandoB;
  String? _operador;
  double? _resultado;
  DateTime? _dataHora;

  /// Define o ID (opcional — só preenchido quando vem do banco).
  ConstrutorDeCalculo comId(int id) {
    _id = id;
    return this;
  }

  /// Define o primeiro operando.
  ConstrutorDeCalculo comOperandoA(double valor) {
    _operandoA = valor;
    return this;
  }

  /// Define o segundo operando.
  ConstrutorDeCalculo comOperandoB(double valor) {
    _operandoB = valor;
    return this;
  }

  /// Define o operador ("+", "-", "×", "÷").
  ConstrutorDeCalculo comOperador(String operador) {
    _operador = operador;
    return this;
  }

  /// Define o resultado da operação.
  ConstrutorDeCalculo comResultado(double valor) {
    _resultado = valor;
    return this;
  }

  /// Define a data e hora do cálculo.
  /// Se não chamado, usa [DateTime.now()] ao construir.
  ConstrutorDeCalculo comDataHora(DateTime data) {
    _dataHora = data;
    return this;
  }

  /// Valida os campos e constrói o objeto [Calculo] imutável.
  ///
  /// Lança [ArgumentError] se um campo obrigatório não foi preenchido.
  /// Isso é o "Fail Fast" — detectamos o erro o mais cedo possível.
  Calculo construir() {
    // ─── Validação ───────────────────────────────────────────────
    if (_operandoA == null) {
      throw ArgumentError('operandoA é obrigatório. Chame .comOperandoA() antes de construir().');
    }
    if (_operandoB == null) {
      throw ArgumentError('operandoB é obrigatório. Chame .comOperandoB() antes de construir().');
    }
    if (_operador == null || _operador!.isEmpty) {
      throw ArgumentError('operador é obrigatório. Chame .comOperador() antes de construir().');
    }
    if (_resultado == null) {
      throw ArgumentError('resultado é obrigatório. Chame .comResultado() antes de construir().');
    }

    // ─── Construção ──────────────────────────────────────────────
    return Calculo(
      id: _id,
      operandoA: _operandoA!,
      operandoB: _operandoB!,
      operador: _operador!,
      resultado: _resultado!,
      // Se dataHora não foi definida, usa o momento atual
      dataHora: _dataHora ?? DateTime.now(),
    );
  }
}
