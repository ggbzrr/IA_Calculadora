/// Tema visual do aplicativo.
///
/// Centraliza todas as definições visuais: cores, fontes, estilos de botões.
/// Mantendo aqui, mudar o visual inteiro do app é alterar um único arquivo.
///
/// CAMADA: Núcleo — compartilhado pela apresentação.
library;

import 'package:flutter/material.dart';

/// Classe de tema do aplicativo.
///
/// Contém constantes de cores e o ThemeData completo.
/// Usar constantes garante que o Flutter não recrie os objetos a cada build.
abstract class TemaDoApp {
  // ─── Paleta de Cores ───────────────────────────────────────────

  /// Cor de fundo principal (cinza escuro)
  static const corFundo = Color(0xFF1C1C1E);

  /// Cor de fundo do visor (ligeiramente mais claro)
  static const corFundoVisor = Color(0xFF2C2C2E);

  /// Cor dos botões numéricos
  static const corBotaoNumero = Color(0xFF3A3A3C);

  /// Cor dos botões de operação (+, -, ×, ÷)
  static const corBotaoOperacao = Color(0xFFFF9F0A);

  /// Cor dos botões de função (C, ⌫, ↩, ↪)
  static const corBotaoFuncao = Color(0xFF636366);

  /// Cor do botão de igual (=)
  static const corBotaoIgual = Color(0xFFFF9F0A);

  /// Cor do texto principal (branco)
  static const corTexto = Color(0xFFFFFFFF);

  /// Cor do texto secundário (cinza claro)
  static const corTextoSecundario = Color(0xFF8E8E93);

  /// Cor de destaque (laranja — igual aos botões de operação)
  static const corDestaque = Color(0xFFFF9F0A);

  /// Cor de erro (vermelho)
  static const corErro = Color(0xFFFF453A);

  /// Cor de sucesso (verde)
  static const corSucesso = Color(0xFF30D158);

  // ─── ThemeData ─────────────────────────────────────────────────

  /// Retorna o ThemeData completo do aplicativo.
  static ThemeData get tema => obterTema();

  /// Retorna o ThemeData completo do aplicativo.
  static ThemeData obterTema() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: corFundo,
      colorScheme: const ColorScheme.dark(
        primary: corDestaque,
        surface: corFundoVisor,
        error: corErro,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: corFundo,
        foregroundColor: corTexto,
        elevation: 0,
        centerTitle: false,
      ),
      textTheme: const TextTheme(
        // Usado no visor principal da calculadora
        displayLarge: TextStyle(
          fontSize: 64,
          fontWeight: FontWeight.w300,
          color: corTexto,
          letterSpacing: -2,
        ),
        // Usado na expressão abaixo do visor
        bodyMedium: TextStyle(
          fontSize: 18,
          color: corTextoSecundario,
        ),
        // Usado nos botões
        titleLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w400,
          color: corTexto,
        ),
        // Usado no histórico
        bodyLarge: TextStyle(
          fontSize: 16,
          color: corTexto,
        ),
        bodySmall: TextStyle(
          fontSize: 13,
          color: corTextoSecundario,
        ),
      ),
    );
  }
}
