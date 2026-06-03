/// Implementação da fonte de dados usando SQLite.
///
/// SOBRE O SQLite:
/// - Banco relacional (SQL), o mais usado do mundo
/// - Usa comandos SQL: CREATE TABLE, INSERT INTO, SELECT *, DELETE FROM
/// - sqflite: pacote Flutter para Android/iOS
/// - sqflite_common_ffi: suporte Windows/Linux/macOS
///
/// PADRÃO Observer simulado:
/// SQLite não tem watch nativo como o Isar.
/// Solução: StreamController.broadcast() que alimentamos manualmente
/// após cada operação de escrita (INSERT, DELETE).
library;

import 'dart:async';
import 'dart:io';
import 'package:calculadora/funcionalidades/calculadora/dominio/entidades/calculo.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../adaptadores/adaptador_calculo_sqlite.dart';
import 'fonte_de_dados_local.dart';

class FonteDeDadosSQLite implements FonteDeDadosLocal {
  Database? _banco;
  final _adaptador = const AdaptadorCalculoSQLite();

  // StreamController.broadcast() permite múltiplos listeners ao mesmo tempo.
  // (broadcast vs single-subscription: broadcast = vários ouvintes ao mesmo tempo)
  final _controlador = StreamController<List<Calculo>>.broadcast();

  @override
  Future<void> inicializar() async {
    // No Windows/Linux/macOS, inicializa o FFI antes de usar o sqflite
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dir = await getApplicationDocumentsDirectory();
    final dbDir = Directory(join(dir.path, 'calculadora_app', 'db'));
    if (!await dbDir.exists()) await dbDir.create(recursive: true);
    final caminho = join(dbDir.path, 'calculadora_sqlite.db');

    _banco = await openDatabase(
      caminho,
      version: 1,
      onCreate: (db, versao) async {
        // SQL para criar a tabela de cálculos.
        // Cada coluna corresponde a um campo da entidade Calculo.
        await db.execute('''
          CREATE TABLE calculos (
            id         INTEGER PRIMARY KEY AUTOINCREMENT,
            operando_a REAL    NOT NULL,
            operando_b REAL    NOT NULL,
            operador   TEXT    NOT NULL,
            resultado  REAL    NOT NULL,
            data_hora  TEXT    NOT NULL
          )
        ''');
      },
    );

    // Emite a lista inicial ao abrir o banco
    await _notificarObservadores();
  }

  @override
  Future<void> fechar() async {
    await _banco?.close();
    _banco = null;
    await _controlador.close();
  }

  @override
  Future<int> inserirCalculo(Calculo calculo) async {
    final id = await _banco!.insert(
      'calculos',
      _adaptador.deEntidade(calculo),
    );
    // Após escrever, notifica todos os observadores (Padrão Observer)
    await _notificarObservadores();
    return id;
  }

  @override
  Future<List<Calculo>> buscarTodosCalculos() async {
    final mapas = await _banco!.query(
      'calculos',
      orderBy: 'data_hora DESC', // Mais recente primeiro
    );
    return mapas.map(_adaptador.paraEntidade).toList();
  }

  @override
  Future<void> apagarTodosCalculos() async {
    await _banco!.delete('calculos');
    await _notificarObservadores();
  }

  @override
  Stream<List<Calculo>> observarTodosCalculos() {
    // Emite a lista atual imediatamente para quem se inscrever agora,
    // depois continua emitindo a cada insert/delete via _notificarObservadores.
    // Isso resolve o problema do StreamController.broadcast() que não tem
    // "fireImmediately" nativo como o Isar.
    _notificarObservadores();
    return _controlador.stream;
  }

  /// Lê a lista atual e injeta no stream — todos os listeners recebem.
  Future<void> _notificarObservadores() async {
    if (_banco == null || _controlador.isClosed) return;
    final lista = await buscarTodosCalculos();
    _controlador.add(lista);
  }
}
