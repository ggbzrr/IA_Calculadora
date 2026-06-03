/// Testes unitários do Padrão Mediator.
library;

import 'package:calculadora/funcionalidades/configuracoes/dominio/entidades/configuracao_app.dart';
import 'package:calculadora/nucleo/eventos/evento_do_app.dart';
import 'package:calculadora/nucleo/eventos/mediador_de_eventos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MediadorDeEventos (Mediator)', () {
    late MediadorDeEventos mediador;

    setUp(() {
      mediador = MediadorDeEventos();
    });

    test('deve notificar inscrito quando evento é publicado', () {
      BancoDeDadosTrocadoEvento? recebido;

      mediador.inscrever<BancoDeDadosTrocadoEvento>((e) => recebido = e);
      mediador.publicar(const BancoDeDadosTrocadoEvento(novoTipo: TipoBancoDeDados.sqlite));

      expect(recebido, isNotNull);
    });

    test('deve parar de notificar após cancelar inscrição', () {
      int contagem = 0;
      final cancelar = mediador.inscrever<HistoricoLimpoEvento>((_) => contagem++);

      mediador.publicar(const HistoricoLimpoEvento());
      expect(contagem, equals(1));

      cancelar(); // Cancela a inscrição

      mediador.publicar(const HistoricoLimpoEvento());
      expect(contagem, equals(1)); // Não foi incrementado
    });

    test('não deve notificar inscrito de outro tipo de evento', () {
      bool notificado = false;

      mediador.inscrever<HistoricoLimpoEvento>((_) => notificado = true);
      mediador.publicar(const BancoDeDadosTrocadoEvento(novoTipo: TipoBancoDeDados.isar)); // Tipo diferente!

      expect(notificado, isFalse);
    });

    test('deve notificar múltiplos inscritos no mesmo evento', () {
      int contagem = 0;

      mediador.inscrever<HistoricoLimpoEvento>((_) => contagem++);
      mediador.inscrever<HistoricoLimpoEvento>((_) => contagem++);
      mediador.publicar(const HistoricoLimpoEvento());

      expect(contagem, equals(2));
    });

    test('deve funcionar sem inscritos (não deve lançar exceção)', () {
      expect(
        () => mediador.publicar(const HistoricoLimpoEvento()),
        returnsNormally,
      );
    });
  });
}
