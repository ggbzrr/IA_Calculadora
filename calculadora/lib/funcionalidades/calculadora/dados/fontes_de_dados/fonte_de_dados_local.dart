/// Interface da fonte de dados local.
///
/// PRINCÍPIO: DIP — o repositório depende desta interface,
/// não de Isar ou SQLite diretamente.
///
/// ANALOGIA: Carregador universal USB-C.
/// O contrato é: fornecer energia. Não importa se vem de tomada,
/// powerbank ou painel solar.
library;

import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';

abstract class FonteDeDadosLocal {
  Future<void> inicializar();
  Future<void> fechar();
  Future<int> inserirCalculo(Calculo calculo);
  Future<List<Calculo>> buscarTodosCalculos();
  Future<void> apagarTodosCalculos();

  /// Stream reativo (Padrão Observer).
  /// Emite a lista atualizada sempre que o banco muda.
  Stream<List<Calculo>> observarTodosCalculos();
}
