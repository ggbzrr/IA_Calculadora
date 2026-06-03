/// Mediador central de eventos do aplicativo.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Mediator                                 ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O Mediator centraliza a comunicação entre objetos que       ║
/// ║  não devem se conhecer diretamente. Em vez de A falar com B, ║
/// ║  A fala com o Mediator, e o Mediator avisa B.               ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Torre de controle de aeroporto: os aviões não falam entre   ║
/// ║  si — todos falam com a torre, que coordena tudo.            ║
/// ║                                                              ║
/// ║  SEM Mediator (Cubits acoplados):                            ║
/// ║    class CalculadoraCubit {                                   ║
/// ║      final HistoricoCubit historicoCubit; // Dependência!    ║
/// ║      void calcular() {                                       ║
/// ║        historicoCubit.recarregar(); // Acoplamento direto!   ║
/// ║      }                                                       ║
/// ║    }                                                         ║
/// ║                                                              ║
/// ║  COM Mediator (desacoplado):                                 ║
/// ║    class CalculadoraCubit {                                   ║
/// ║      final MediadorDeEventos mediador;                       ║
/// ║      void calcular() {                                       ║
/// ║        mediador.publicar(CalculoRealizadoEvento(...));        ║
/// ║        // Quem se inscreveu recebe — sem saber quem publica  ║
/// ║      }                                                       ║
/// ║    }                                                         ║
/// ╚══════════════════════════════════════════════════════════════╝
///
/// CAMADA: Núcleo — singleton registrado no GetIt.
library;

import 'evento_do_app.dart';

/// Gerencia a publicação e a inscrição em eventos do aplicativo.
class MediadorDeEventos {
  /// Mapa interno: tipo do evento → lista de callbacks inscritos.
  ///
  /// Usamos Function(EventoDoApp) como tipo genérico para poder
  /// armazenar callbacks de diferentes tipos de evento na mesma lista.
  final Map<Type, List<Function(EventoDoApp)>> _inscricoes = {};

  /// Inscreve um callback para receber eventos do tipo [T].
  ///
  /// Retorna uma função que, quando chamada, CANCELA a inscrição.
  /// Sempre guarde e chame o cancelador quando o objeto for destruído
  /// (ex: no close() do Cubit) para evitar vazamento de memória.
  ///
  /// Exemplo de uso:
  ///   final cancelar = mediador.inscrever<CalculoRealizadoEvento>((e) {
  ///     print('Novo cálculo: ${e.resultado}');
  ///   });
  ///   // Mais tarde, ao destruir o objeto:
  ///   cancelar();
  Function() inscrever<T extends EventoDoApp>(void Function(T) callback) {
    // Garante que a lista para este tipo de evento existe
    _inscricoes.putIfAbsent(T, () => []);

    // Cria um wrapper que faz o cast seguro antes de chamar o callback
    // O cast é seguro porque só publicamos o tipo correto de evento aqui
    final wrapper = (EventoDoApp evento) => callback(evento as T);

    _inscricoes[T]!.add(wrapper);

    // Retorna a função de cancelamento
    return () {
      _inscricoes[T]?.remove(wrapper);
    };
  }

  /// Publica um evento para todos os inscritos naquele tipo.
  ///
  /// Exemplo de uso:
  ///   mediador.publicar(CalculoRealizadoEvento(resultado: 42.0));
  void publicar(EventoDoApp evento) {
    // Busca os callbacks inscritos para o tipo exato deste evento
    final callbacks = _inscricoes[evento.runtimeType];

    if (callbacks != null && callbacks.isNotEmpty) {
      // Itera numa cópia para evitar problemas se um callback
      // cancelar a inscrição durante a iteração
      for (final callback in List.from(callbacks)) {
        callback(evento);
      }
    }
  }

  /// Remove todas as inscrições (usado em testes para resetar o estado).
  void limpar() {
    _inscricoes.clear();
  }
}
