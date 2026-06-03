/// Implementação da fonte de dados usando o banco Isar.
///
/// SOBRE O ISAR:
/// - Banco NoSQL orientado a objetos, feito para Flutter
/// - Não usa SQL — dados salvos como objetos Dart diretamente
/// - Usa anotações (@collection, @Id) para definir o schema
/// - Suporte NATIVO a streams (watch) — perfeito para o Padrão Observer
///
/// DIFERENÇA ISAR × SQLite:
/// ┌──────────────┬──────────────────────┬─────────────────────────┐
/// │              │ Isar                 │ SQLite                  │
/// ├──────────────┼──────────────────────┼─────────────────────────┤
/// │ Tipo         │ NoSQL (objetos)      │ SQL (tabelas)           │
/// │ Schema       │ Anotações Dart       │ CREATE TABLE (SQL)      │
/// │ Inserir      │ collection.put()     │ INSERT INTO tabela ...  │
/// │ Buscar       │ collection.where()   │ SELECT * FROM tabela    │
/// │ Observer     │ Nativo (watch)       │ Simulado (StreamCtrl)   │
/// └──────────────┴──────────────────────┴─────────────────────────┘
library;

import 'dart:io';
import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';
import 'package:isar/isar.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../adaptadores/adaptador_calculo_isar.dart';
import '../modelos/modelo_calculo_isar.dart';
import 'fonte_de_dados_local.dart';

class FonteDeDadosIsar implements FonteDeDadosLocal {
  Isar? _isar;
  final _adaptador = const AdaptadorCalculoIsar();

  @override
  Future<void> inicializar() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbDir = Directory(join(dir.path, 'calculadora_app', 'db'));
    if (!await dbDir.exists()) await dbDir.create(recursive: true);
    _isar = await Isar.open(
      [ModeloCalculoIsarSchema],
      directory: dbDir.path,
      name: 'calculadora_isar',
    );
  }

  @override
  Future<void> fechar() async {
    await _isar?.close();
    _isar = null;
  }

  @override
  Future<int> inserirCalculo(Calculo calculo) async {
    // writeTxn = "write transaction": agrupa operações de escrita.
    // Se algo falhar dentro do bloco, TUDO é desfeito (atomicidade).
    return await _isar!.writeTxn(() async {
      final modelo = _adaptador.deEntidade(calculo);
      return await _isar!.modeloCalculoIsars.put(modelo);
    });
  }

  @override
  Future<List<Calculo>> buscarTodosCalculos() async {
    final modelos = await _isar!.modeloCalculoIsars
        .where()
        .sortByDataHoraDesc()
        .findAll();
    return modelos.map(_adaptador.paraEntidade).toList();
  }

  @override
  Future<void> apagarTodosCalculos() async {
    await _isar!.writeTxn(() async {
      await _isar!.modeloCalculoIsars.clear();
    });
  }

  @override
  Stream<List<Calculo>> observarTodosCalculos() {
    // Isar tem watch NATIVO — emite a lista toda vez que a collection muda.
    // fireImmediately: true → emite a lista atual imediatamente ao subscribir.
    return _isar!.modeloCalculoIsars
        .where()
        .sortByDataHoraDesc()
        .watch(fireImmediately: true)
        .map((modelos) => modelos.map(_adaptador.paraEntidade).toList());
  }
}
