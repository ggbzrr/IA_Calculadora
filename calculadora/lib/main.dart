/// Ponto de entrada do aplicativo.
///
/// RESPONSABILIDADE:
/// 1. Inicializar o SQLite para Windows (sqflite_common_ffi)
/// 2. Inicializar o sistema de injeção de dependências (GetIt)
/// 3. Entregar o controle ao widget raiz (Aplicativo)
library;

import 'package:calculadora/nucleo/di/injecao_de_dependencias.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'aplicativo.dart';

Future<void> main() async {
  // Garante que os bindings do Flutter estejam prontos antes de
  // chamar qualquer código nativo (banco de dados, etc.).
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o SQLite para desktop (Windows/Linux/macOS).
  // Em Android/iOS o sqflite já funciona sem isso.
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  // Configura todas as dependências (GetIt) antes de mostrar qualquer tela.
  await configurarDependencias();

  runApp(const Aplicativo());
}
