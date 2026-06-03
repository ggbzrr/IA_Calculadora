# Plano: Calculadora Flutter — Arquitetura Limpa Completa + Todos os Padrões

## Contexto

Projeto didático de uma calculadora em Flutter (Windows + Android) cujo objetivo principal é **aprender arquitetura de software na prática**. Cada decisão de design será documentada com comentários explicativos nos fontes. O app inclui: operações matemáticas básicas (+, -, ×, ÷), histórico de cálculos persistido em banco de dados, desfazer/refazer ações, e uma tela de configurações para alternar entre dois bancos (Isar e SQLite) em tempo de execução.

---

## Catálogo de Padrões Utilizados

| # | Padrão | Onde | Para quê |
|---|--------|------|----------|
| 1 | **Clean Architecture** | Estrutura inteira (3 camadas) | Separar regras de negócio de frameworks |
| 2 | **Strategy** | `Operacao` → `Soma`, `Subtracao`, `Multiplicacao`, `Divisao` | Operações intercambiáveis |
| 3 | **Repository** | `RepositorioDeCalculos` (interface) → `Impl` | Abstrair acesso a dados |
| 4 | **Dependency Injection** | `GetIt` | Classes recebem dependências de fora |
| 5 | **Service Locator** | `GetIt` como catálogo central | Registro/busca de dependências |
| 6 | **Registry** | `registroDeOperacoes` (Map) | Mapear símbolos às implementações |
| 7 | **Result/Either** | `Resultado<T>` → `Sucesso` / `Falha` | Erros sem exceções |
| 8 | **BLoC/Cubit** | Cubits de cada feature | Fluxo unidirecional de estado |
| 9 | **DTO/Model** | `ModeloCalculoIsar`, `ModeloCalculoSQLite` | Converter entidade ↔ formato do banco |
| 10 | **Page Object Model** | `appium_testes/paginas/` | Separar locators dos testes E2E |
| 11 | **Command** | `ComandoCalculadora` → `ComandoDigitar`, `ComandoCalcular`, etc. | **Desfazer/Refazer (undo/redo)** |
| 12 | **Observer** | Streams reativas do banco → UI atualiza automaticamente | **Histórico em tempo real** |
| 13 | **Adapter** | `AdaptadorCalculoIsar`, `AdaptadorCalculoSQLite` | **Conversão formalizada entidade ↔ modelo** |
| 14 | **Builder** | `ConstrutorDeCalculo` | **Construção fluente de objetos complexos** |
| 15 | **Decorator** | `OperacaoComLog` envolve qualquer `Operacao` | **Adicionar logging sem alterar operações** |
| 16 | **Mediator** | `MediadorDeEventos` | **Comunicação entre Cubits desacoplada** |

### Princípios SOLID

| Princípio | Onde |
|-----------|------|
| **S** — Responsabilidade Única | `Soma` só soma, `RepositorioImpl` só persiste, `Cubit` só gerencia estado |
| **O** — Aberto/Fechado | Nova operação = nova classe, sem alterar código existente |
| **L** — Substituição de Liskov | `FonteDeDadosIsar` e `FonteDeDadosSQLite` são intercambiáveis |
| **I** — Segregação de Interface | `Operacao` tem só `executar()` e `simbolo` |
| **D** — Inversão de Dependência | Domínio define interfaces, Dados implementa |

---

## 1. Visão Geral da Arquitetura

```
┌──────────────────────────────────────────────────────────────────┐
│                         APRESENTAÇÃO                             │
│  (Páginas, Widgets, Cubits — o que o usuário vê e interage)     │
│                                                                  │
│  PaginaCalculadora   PaginaHistorico   PaginaConfiguracoes       │
│        │                   │                  │                  │
│  CalculadoraCubit    HistoricoCubit    ConfiguracoesCubit        │
│        │                   │                  │                  │
│        └───────────┬───────┘──────────────────┘                  │
│                    ▼                                             │
│            MediadorDeEventos  ← (Padrão Mediator)               │
│     Cubits se comunicam sem se conhecerem diretamente            │
└───────────────────────┬──────────────────────────────────────────┘
                        │
                        ▼
┌──────────────────────────────────────────────────────────────────┐
│                          DOMÍNIO                                 │
│  (Regras de negócio puras — ZERO dependência externa)           │
│                                                                  │
│  Entidades:     Calculo, ConfiguracaoApp                        │
│  Builder:       ConstrutorDeCalculo  ← (Padrão Builder)         │
│  Operações:     Operacao (interface)  ← (Padrão Strategy)       │
│                 ├── Soma                                         │
│                 ├── Subtracao                                    │
│                 ├── Multiplicacao                                │
│                 └── Divisao                                      │
│  Decoradores:   OperacaoComLog  ← (Padrão Decorator)            │
│  Comandos:      ComandoCalculadora (interface) ← (Padrão Command)│
│                 ├── ComandoDigitar                               │
│                 ├── ComandoEscolherOperador                      │
│                 ├── ComandoCalcular                              │
│                 └── ComandoLimpar                                │
│  Casos de Uso:  RealizarCalculo, BuscarHistorico, LimparHistorico│
│  Repositórios:  RepositorioDeCalculos (interface)               │
│  Eventos:       EventoDoApp (interface)  ← (Padrão Observer)    │
│                 ├── CalculoRealizado                             │
│                 ├── HistoricoLimpo                               │
│                 └── BancoDeDadosTrocado                          │
└───────────────────────┬──────────────────────────────────────────┘
                        │
                        ▼
┌──────────────────────────────────────────────────────────────────┐
│                          DADOS                                   │
│  (Implementações concretas — frameworks e pacotes)              │
│                                                                  │
│  FonteDeDadosLocal (interface)                                   │
│       ├── FonteDeDadosIsar                                       │
│       └── FonteDeDadosSQLite                                     │
│  Adaptadores:  ← (Padrão Adapter)                               │
│       ├── AdaptadorCalculoIsar                                   │
│       └── AdaptadorCalculoSQLite                                 │
│  RepositorioDeCalculosImpl                                       │
│  RepositorioDeConfiguracoesImpl (SharedPreferences)             │
└──────────────────────────────────────────────────────────────────┘
```

### Por que 3 camadas?

| Camada | Regra | Benefício |
|--------|-------|-----------|
| **Domínio** | Não importa NADA de fora (nem Flutter, nem banco) | Pode ser reutilizada em qualquer plataforma. Os testes rodam sem emulador. |
| **Dados** | Implementa as interfaces do Domínio | Trocar Isar por SQLite (ou por uma API REST no futuro) não muda uma linha do Domínio. |
| **Apresentação** | Depende apenas do Domínio (via Casos de Uso) | Mudar a UI (Material para Cupertino, por ex.) não afeta regras de negócio. |

**Regra de ouro**: as setas de dependência apontam **sempre para dentro** (Apresentação → Domínio ← Dados). O Domínio nunca sabe que os outros existem.

---

## 2. Estrutura Completa de Pastas

```
lib/
├── main.dart                                    # Ponto de entrada — inicializa DI e roda o app
├── aplicativo.dart                              # MaterialApp, tema, rotas nomeadas
│
├── nucleo/                                      # Código compartilhado entre features
│   ├── erros/
│   │   ├── excecoes.dart                        # ExcecaoDivisaoPorZero, ExcecaoOverflow
│   │   └── falhas.dart                          # Classe Falha (para camada de domínio)
│   ├── resultado/
│   │   └── resultado.dart                       # Classe Resultado<T> — Sucesso | Falha
│   ├── di/
│   │   └── injecao_de_dependencias.dart         # Configuração do GetIt
│   ├── eventos/
│   │   ├── evento_do_app.dart                   # Interface base dos eventos (Observer)
│   │   └── mediador_de_eventos.dart             # Mediator — distribui eventos entre Cubits
│   └── tema/
│       └── tema_do_app.dart                     # Cores, tipografia, estilos dos botões
│
├── funcionalidades/
│   │
│   ├── calculadora/
│   │   ├── dominio/
│   │   │   ├── entidades/
│   │   │   │   └── calculo.dart                 # Campos: operandoA, operandoB, operador,
│   │   │   │                                    #         resultado, dataHora
│   │   │   ├── construtores/
│   │   │   │   └── construtor_de_calculo.dart   # Builder — construção fluente de Calculo
│   │   │   ├── operacoes/
│   │   │   │   ├── operacao.dart                # Classe abstrata — contrato Strategy
│   │   │   │   ├── soma.dart                    # implements Operacao — símbolo "+"
│   │   │   │   ├── subtracao.dart               # implements Operacao — símbolo "-"
│   │   │   │   ├── multiplicacao.dart           # implements Operacao — símbolo "×"
│   │   │   │   ├── divisao.dart                 # implements Operacao — símbolo "÷"
│   │   │   │   ├── operacao_com_log.dart        # Decorator — envolve qualquer Operacao
│   │   │   │   │                                #   e adiciona logging sem alterar a original
│   │   │   │   └── registro_de_operacoes.dart   # Registry — mapa símbolo → instância
│   │   │   ├── comandos/
│   │   │   │   ├── comando_calculadora.dart     # Interface Command — executar() + desfazer()
│   │   │   │   ├── comando_digitar.dart         # Adiciona dígito ao visor
│   │   │   │   ├── comando_escolher_operador.dart # Seleciona operação (+, -, ×, ÷)
│   │   │   │   ├── comando_calcular.dart        # Executa o cálculo e salva resultado
│   │   │   │   ├── comando_limpar.dart          # Limpa o visor (C)
│   │   │   │   └── historico_de_comandos.dart   # Pilhas de undo/redo
│   │   │   ├── repositorios/
│   │   │   │   └── repositorio_de_calculos.dart # Interface abstrata (porta de saída)
│   │   │   └── casos_de_uso/
│   │   │       ├── realizar_calculo.dart        # Recebe operandos + operador → retorna Resultado
│   │   │       │                                #   e salva no repositório
│   │   │       ├── buscar_historico.dart         # Retorna List<Calculo> do repositório
│   │   │       ├── observar_historico.dart       # Retorna Stream<List<Calculo>> (Observer)
│   │   │       └── limpar_historico.dart         # Apaga todos os registros
│   │   │
│   │   ├── dados/
│   │   │   ├── adaptadores/
│   │   │   │   ├── adaptador_de_calculo.dart    # Interface Adapter — paraEntidade() / deEntidade()
│   │   │   │   ├── adaptador_calculo_isar.dart  # Converte Calculo ↔ ModeloCalculoIsar
│   │   │   │   └── adaptador_calculo_sqlite.dart# Converte Calculo ↔ Map<String, dynamic>
│   │   │   ├── modelos/
│   │   │   │   ├── modelo_calculo_isar.dart     # @collection — schema do Isar com anotações
│   │   │   │   └── modelo_calculo_sqlite.dart   # Mapeamento para Map<String, dynamic> (SQL)
│   │   │   ├── fontes_de_dados/
│   │   │   │   ├── fonte_de_dados_local.dart    # Interface abstrata do datasource
│   │   │   │   ├── fonte_de_dados_isar.dart     # CRUD completo usando Isar
│   │   │   │   │                                #   + observarTodos() retorna Stream (Observer)
│   │   │   │   └── fonte_de_dados_sqlite.dart   # CRUD completo usando sqflite
│   │   │   │                                    #   + observarTodos() com polling periódico
│   │   │   └── repositorios/
│   │   │       └── repositorio_de_calculos_impl.dart  # Implementa a interface do domínio
│   │   │                                              #   delegando para FonteDeDadosLocal
│   │   │
│   │   └── apresentacao/
│   │       ├── cubit/
│   │       │   ├── calculadora_cubit.dart        # Gerencia estado da calculadora
│   │       │   │                                 #   Usa HistoricoDeComandos para undo/redo
│   │       │   └── calculadora_estado.dart       # Classe selada com os estados
│   │       ├── paginas/
│   │       │   ├── pagina_calculadora.dart       # Tela principal — display + teclado + undo/redo
│   │       │   └── pagina_historico.dart         # Lista de cálculos (atualiza em tempo real)
│   │       └── widgets/
│   │           ├── visor_da_calculadora.dart     # Widget do display (número atual/resultado)
│   │           ├── botao_da_calculadora.dart     # Widget de um botão individual
│   │           └── teclado_da_calculadora.dart   # Grid de botões (0-9, operadores, =, C, ↩, ↪)
│   │
│   └── configuracoes/
│       ├── dominio/
│       │   ├── entidades/
│       │   │   └── configuracao_app.dart         # enum TipoBancoDeDados { isar, sqlite }
│       │   └── repositorios/
│       │       └── repositorio_de_configuracoes.dart  # Interface abstrata
│       ├── dados/
│       │   └── repositorios/
│       │       └── repositorio_de_configuracoes_impl.dart  # SharedPreferences
│       └── apresentacao/
│           ├── cubit/
│           │   ├── configuracoes_cubit.dart      # Escuta eventos do Mediator
│           │   └── configuracoes_estado.dart
│           └── paginas/
│               └── pagina_configuracoes.dart     # Switch/Toggle para escolher o banco
│
test/
├── unitarios/
│   ├── operacoes/
│   │   ├── soma_teste.dart
│   │   ├── subtracao_teste.dart
│   │   ├── multiplicacao_teste.dart
│   │   ├── divisao_teste.dart
│   │   └── operacao_com_log_teste.dart          # Testa que o Decorator repassa corretamente
│   ├── comandos/
│   │   ├── comando_digitar_teste.dart
│   │   ├── comando_calcular_teste.dart
│   │   └── historico_de_comandos_teste.dart     # Testa undo/redo com sequências
│   ├── construtores/
│   │   └── construtor_de_calculo_teste.dart     # Testa construção fluente
│   ├── adaptadores/
│   │   ├── adaptador_calculo_isar_teste.dart
│   │   └── adaptador_calculo_sqlite_teste.dart
│   ├── casos_de_uso/
│   │   ├── realizar_calculo_teste.dart
│   │   ├── buscar_historico_teste.dart
│   │   ├── observar_historico_teste.dart         # Testa stream reativa
│   │   └── limpar_historico_teste.dart
│   ├── fontes_de_dados/
│   │   ├── fonte_de_dados_isar_teste.dart
│   │   └── fonte_de_dados_sqlite_teste.dart
│   ├── eventos/
│   │   └── mediador_de_eventos_teste.dart        # Testa publish/subscribe
│   └── cubit/
│       ├── calculadora_cubit_teste.dart
│       └── configuracoes_cubit_teste.dart
├── widgets/
│   └── pagina_calculadora_teste.dart
│
appium_testes/                                   # Projeto Python separado
├── conftest.py                                  # Configuração do driver Appium
├── paginas/                                     # Page Object Model
│   ├── pagina_calculadora.py
│   ├── pagina_historico.py
│   └── pagina_configuracoes.py
└── testes/
    ├── teste_operacoes_basicas.py
    ├── teste_casos_limite.py
    ├── teste_desfazer_refazer.py                # NOVO: testa undo/redo via UI
    ├── teste_historico.py
    └── teste_troca_banco.py
```

---

## 3. Detalhamento das Entidades

### Calculo (`calculo.dart`)
```dart
/// Representa um cálculo realizado pelo usuário.
///
/// CAMADA: Domínio — esta classe é uma Entidade pura.
/// Não depende de nenhum framework, banco de dados ou pacote externo.
///
/// PRINCÍPIO SOLID APLICADO:
/// - SRP (Responsabilidade Única): esta classe apenas CARREGA dados.
///   Ela não sabe calcular, não sabe se salvar, não sabe se exibir.
///   Cada uma dessas responsabilidades pertence a outra classe.
class Calculo extends Equatable {
  final int? id;
  final double operandoA;
  final double operandoB;
  final String operador;       // "+", "-", "×", "÷"
  final double resultado;
  final DateTime dataHora;

  // Getter para exibição formatada: "2 + 3 = 5"
  String get expressaoFormatada => ...
}
```

### ConfiguracaoApp (`configuracao_app.dart`)
```dart
/// Configurações globais do aplicativo.
///
/// Atualmente contém apenas a escolha do banco de dados,
/// mas foi projetada para crescer sem quebrar código existente
/// (Open/Closed Principle).
enum TipoBancoDeDados { isar, sqlite }

class ConfiguracaoApp extends Equatable {
  final TipoBancoDeDados tipoBancoAtivo;
}
```

---

## 4. Padrão Strategy (Operações)

### Interface (`operacao.dart`)
```dart
/// Contrato que toda operação matemática deve seguir.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Strategy                                 ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O padrão Strategy permite definir uma FAMÍLIA de algoritmos ║
/// ║  (soma, subtração, etc.), encapsular cada um em sua própria  ║
/// ║  classe, e torná-los intercambiáveis em tempo de execução.   ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Pense num GPS. Você pode escolher a "estratégia" de rota:   ║
/// ║  - Rota mais rápida                                          ║
/// ║  - Rota mais curta                                           ║
/// ║  - Rota sem pedágio                                          ║
/// ║  O GPS (contexto) não muda — só a estratégia de cálculo.     ║
/// ║                                                              ║
/// ║  SEM Strategy (tudo acoplado):                               ║
/// ║    switch(operador) {                                        ║
/// ║      case '+': resultado = a + b;  // Tudo misturado!        ║
/// ║      case '-': resultado = a - b;                            ║
/// ║    }                                                         ║
/// ║                                                              ║
/// ║  COM Strategy (desacoplado):                                 ║
/// ║    final operacao = registroDeOperacoes[operador];            ║
/// ║    final resultado = operacao.executar(a, b);                 ║
/// ║                                                              ║
/// ║  BENEFÍCIO:                                                  ║
/// ║  Para adicionar "potência" (^), basta criar a classe         ║
/// ║  Potencia implements Operacao — NENHUM código existente      ║
/// ║  é alterado. Isso é o Open/Closed Principle na prática.      ║
/// ╚══════════════════════════════════════════════════════════════╝
abstract class Operacao {
  Resultado<double> executar(double a, double b);
  String get simbolo;
  String get nome;
}
```

### Divisão (`divisao.dart`)
```dart
/// Operação de divisão com tratamento de erro para divisor zero.
///
/// PRINCÍPIO: Fail Fast — se o divisor é zero, retornamos Falha
/// IMEDIATAMENTE, sem tentar calcular.
///
/// POR QUE a validação fica AQUI e não no Cubit?
/// Porque "não dividir por zero" é uma REGRA DE NEGÓCIO matemática,
/// não uma regra de interface. Se amanhã usarmos este motor de cálculo
/// numa API REST, a validação continuaria funcionando.
class Divisao implements Operacao {
  @override
  Resultado<double> executar(double a, double b) {
    if (b == 0) {
      return Falha('Erro: divisão por zero');
    }
    final valor = a / b;
    if (valor.isInfinite || valor.isNaN) {
      return Falha('Erro: resultado inválido (overflow)');
    }
    return Sucesso(valor);
  }

  @override
  String get simbolo => '÷';

  @override
  String get nome => 'Divisão';
}
```

### Registro de Operações
```dart
/// Mapa que associa cada símbolo à sua implementação.
///
/// PADRÃO: Registry
/// Para adicionar uma nova operação:
/// 1. Crie a classe (ex: Potencia implements Operacao)
/// 2. Adicione aqui: '**': Potencia()
/// 3. Pronto! O restante do sistema já funciona com ela.
final Map<String, Operacao> registroDeOperacoes = {
  '+': Soma(),
  '-': Subtracao(),
  '×': Multiplicacao(),
  '÷': Divisao(),
};
```

---

## 5. Padrão Decorator (Logging nas Operações)

```dart
/// Decorator que adiciona logging a QUALQUER operação existente.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Decorator                                ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O Decorator "envolve" um objeto existente para adicionar    ║
/// ║  comportamento EXTRA, sem modificar a classe original.       ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Pense em decorar um presente. O presente (objeto original)  ║
/// ║  continua o mesmo — você só adiciona papel de embrulho,      ║
/// ║  laço e etiqueta (comportamento extra) por fora.             ║
/// ║                                                              ║
/// ║  SEM Decorator (modificando a classe original — RUIM):       ║
/// ║    class Soma implements Operacao {                           ║
/// ║      executar(a, b) {                                        ║
/// ║        print('LOG: executando soma');  // Poluiu a classe!   ║
/// ║        return Sucesso(a + b);                                ║
/// ║      }                                                       ║
/// ║    }                                                         ║
/// ║                                                              ║
/// ║  COM Decorator (classe original intacta — BOM):              ║
/// ║    final somaComLog = OperacaoComLog(Soma());                ║
/// ║    somaComLog.executar(2, 3);                                ║
/// ║    // Loga automaticamente, depois delega para Soma          ║
/// ║                                                              ║
/// ║  BENEFÍCIOS:                                                 ║
/// ║  1. Soma, Subtracao, etc. ficam LIMPAS — sem código de log   ║
/// ║  2. O log pode ser ligado/desligado sem alterar nada         ║
/// ║  3. Podemos criar outros decorators: OperacaoComCache,       ║
/// ║     OperacaoComMetrica, etc. — e combiná-los!                ║
/// ╚══════════════════════════════════════════════════════════════╝
class OperacaoComLog implements Operacao {
  /// A operação REAL que será executada (o "presente" dentro do embrulho).
  final Operacao _operacaoInterna;

  OperacaoComLog(this._operacaoInterna);

  @override
  Resultado<double> executar(double a, double b) {
    // 1. ANTES — loga a entrada
    print('[LOG] ${_operacaoInterna.nome}: $a ${_operacaoInterna.simbolo} $b');

    // 2. DELEGA — chama a operação real
    final resultado = _operacaoInterna.executar(a, b);

    // 3. DEPOIS — loga o resultado
    switch (resultado) {
      case Sucesso(valor: final v):
        print('[LOG] ${_operacaoInterna.nome}: resultado = $v');
      case Falha(mensagem: final m):
        print('[LOG] ${_operacaoInterna.nome}: ERRO = $m');
    }

    return resultado;
  }

  @override
  String get simbolo => _operacaoInterna.simbolo;

  @override
  String get nome => _operacaoInterna.nome;
}

/// Uso no registro (ligar/desligar log é trocar UMA linha):
///
/// SEM log:   '+': Soma(),
/// COM log:   '+': OperacaoComLog(Soma()),
```

---

## 6. Padrão Command (Desfazer / Refazer)

```dart
/// Interface que toda ação do usuário na calculadora deve seguir.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Command                                  ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O Command encapsula uma AÇÃO como um objeto. Cada ação      ║
/// ║  sabe como se executar E como se desfazer.                   ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Pense no Ctrl+Z do seu editor de texto. Cada tecla que      ║
/// ║  você pressiona vira um "comando" guardado numa pilha.       ║
/// ║  O Ctrl+Z tira o último comando da pilha e chama desfazer(). ║
/// ║  O Ctrl+Y (redo) recoloca o comando e chama executar().      ║
/// ║                                                              ║
/// ║  SEM Command:                                                ║
/// ║    Não há como desfazer. O Cubit muda o estado diretamente   ║
/// ║    e não guarda o que fez nem como reverter.                  ║
/// ║                                                              ║
/// ║  COM Command:                                                ║
/// ║    Cada ação é um objeto com executar() e desfazer().         ║
/// ║    O HistoricoDeComandos mantém duas pilhas:                 ║
/// ║    - pilhaDesfazer: comandos já executados                   ║
/// ║    - pilhaRefazer: comandos desfeitos (para redo)            ║
/// ║                                                              ║
/// ║  FLUXO:                                                      ║
/// ║    1. Usuário digita "5"                                     ║
/// ║       → cria ComandoDigitar("5"), chama executar()            ║
/// ║       → empilha em pilhaDesfazer                             ║
/// ║    2. Usuário digita "3"                                     ║
/// ║       → cria ComandoDigitar("3"), chama executar()            ║
/// ║       → empilha em pilhaDesfazer                             ║
/// ║    3. Usuário toca "Desfazer" (↩)                            ║
/// ║       → desempilha ComandoDigitar("3"), chama desfazer()     ║
/// ║       → move para pilhaRefazer                               ║
/// ║       → visor volta a mostrar "5"                            ║
/// ║    4. Usuário toca "Refazer" (↪)                             ║
/// ║       → desempilha ComandoDigitar("3") do refazer            ║
/// ║       → chama executar() de novo → visor mostra "53"         ║
/// ╚══════════════════════════════════════════════════════════════╝
abstract class ComandoCalculadora {
  /// Executa a ação. Recebe o estado atual e retorna o novo estado.
  EstadoDoVisor executar(EstadoDoVisor estadoAtual);

  /// Desfaz a ação. Recebe o estado atual e retorna o estado anterior.
  EstadoDoVisor desfazer(EstadoDoVisor estadoAtual);

  /// Descrição legível do comando (para debug/log).
  String get descricao;
}

/// Estado simplificado do visor, usado pelos comandos.
/// Separado do CalculadoraEstado (Cubit) para manter o Command
/// independente do framework BLoC.
class EstadoDoVisor {
  final String textoVisor;
  final double? operandoA;
  final String? operador;
  final bool aguardandoOperandoB;
}
```

### Exemplo: ComandoDigitar
```dart
/// Comando que adiciona um dígito ao visor.
///
/// executar(): concatena o dígito ao texto do visor
///   "5" + digitar("3") → "53"
///
/// desfazer(): remove o último caractere do visor
///   "53" + desfazer() → "5"
class ComandoDigitar implements ComandoCalculadora {
  final String digito;  // O dígito que será adicionado ("0" a "9" ou ".")

  ComandoDigitar(this.digito);

  @override
  EstadoDoVisor executar(EstadoDoVisor estadoAtual) {
    final novoTexto = estadoAtual.textoVisor == '0'
        ? digito  // Substitui o "0" inicial
        : estadoAtual.textoVisor + digito;  // Concatena
    return estadoAtual.copiarCom(textoVisor: novoTexto);
  }

  @override
  EstadoDoVisor desfazer(EstadoDoVisor estadoAtual) {
    final texto = estadoAtual.textoVisor;
    final novoTexto = texto.length <= 1 ? '0' : texto.substring(0, texto.length - 1);
    return estadoAtual.copiarCom(textoVisor: novoTexto);
  }

  @override
  String get descricao => 'Digitar $digito';
}
```

### HistoricoDeComandos (gerenciador de undo/redo)
```dart
/// Gerencia as pilhas de desfazer e refazer.
///
/// COMO FUNCIONA:
/// ┌─────────────────────────────────────────────────────┐
/// │  Pilha Desfazer          Pilha Refazer              │
/// │  ┌──────────────┐        ┌──────────────┐           │
/// │  │ Digitar "3"  │ ←top   │              │           │
/// │  │ Digitar "5"  │        │              │           │
/// │  │ Limpar       │        │              │           │
/// │  └──────────────┘        └──────────────┘           │
/// │                                                      │
/// │  Após desfazer():                                    │
/// │  ┌──────────────┐        ┌──────────────┐           │
/// │  │ Digitar "5"  │ ←top   │ Digitar "3"  │ ←top      │
/// │  │ Limpar       │        │              │           │
/// │  └──────────────┘        └──────────────┘           │
/// │                                                      │
/// │  Após refazer():                                     │
/// │  ┌──────────────┐        ┌──────────────┐           │
/// │  │ Digitar "3"  │ ←top   │              │           │
/// │  │ Digitar "5"  │        │              │           │
/// │  │ Limpar       │        │              │           │
/// │  └──────────────┘        └──────────────┘           │
/// └─────────────────────────────────────────────────────┘
///
/// REGRA IMPORTANTE:
/// Quando o usuário executa um NOVO comando após ter desfeito algo,
/// a pilha de refazer é LIMPA. Isso é o comportamento padrão
/// (igual ao Ctrl+Z do Word/VSCode).
class HistoricoDeComandos {
  final List<ComandoCalculadora> _pilhaDesfazer = [];
  final List<ComandoCalculadora> _pilhaRefazer = [];

  bool get podeDesfazer => _pilhaDesfazer.isNotEmpty;
  bool get podeRefazer => _pilhaRefazer.isNotEmpty;

  EstadoDoVisor executar(ComandoCalculadora comando, EstadoDoVisor estadoAtual) {
    final novoEstado = comando.executar(estadoAtual);
    _pilhaDesfazer.add(comando);
    _pilhaRefazer.clear();  // Novo comando limpa o redo
    return novoEstado;
  }

  EstadoDoVisor desfazer(EstadoDoVisor estadoAtual) {
    if (!podeDesfazer) return estadoAtual;
    final comando = _pilhaDesfazer.removeLast();
    final estadoAnterior = comando.desfazer(estadoAtual);
    _pilhaRefazer.add(comando);
    return estadoAnterior;
  }

  EstadoDoVisor refazer(EstadoDoVisor estadoAtual) {
    if (!podeRefazer) return estadoAtual;
    final comando = _pilhaRefazer.removeLast();
    final novoEstado = comando.executar(estadoAtual);
    _pilhaDesfazer.add(comando);
    return novoEstado;
  }
}
```

---

## 7. Padrão Observer (Histórico em Tempo Real)

```dart
/// Caso de uso que retorna um STREAM de cálculos (atualização em tempo real).
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Observer                                 ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O Observer permite que um objeto (o "observado") NOTIFIQUE  ║
/// ║  automaticamente todos os interessados (os "observadores")   ║
/// ║  quando seu estado muda.                                     ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Pense numa newsletter. Você se inscreve (subscribe) e       ║
/// ║  recebe atualizações automaticamente. Não precisa ficar      ║
/// ║  entrando no site para verificar se tem novidade.            ║
/// ║                                                              ║
/// ║  SEM Observer:                                               ║
/// ║    // A tela de histórico precisa ser ATUALIZADA MANUALMENTE ║
/// ║    // depois de cada cálculo. Se esquecer, fica desatualizada║
/// ║    Navigator.pop(); // volta pro histórico                   ║
/// ║    historicoCubit.recarregar(); // tem que lembrar de chamar!║
/// ║                                                              ║
/// ║  COM Observer:                                               ║
/// ║    // O histórico se INSCREVE no stream do banco             ║
/// ║    // Quando um novo cálculo é salvo, a lista atualiza       ║
/// ║    // AUTOMATICAMENTE — ninguém precisa lembrar de nada      ║
/// ║    fonteDeDados.observarTodosCalculos().listen((lista) {     ║
/// ║      emit(HistoricoCarregado(lista));                        ║
/// ║    });                                                       ║
/// ║                                                              ║
/// ║  NESTE PROJETO:                                              ║
/// ║  - Isar tem suporte nativo a streams (collection.watch())    ║
/// ║  - SQLite não tem, então simulamos com um StreamController   ║
/// ║    que emite a lista atualizada após cada insert/delete      ║
/// ╚══════════════════════════════════════════════════════════════╝
class ObservarHistorico {
  final RepositorioDeCalculos _repositorio;

  ObservarHistorico(this._repositorio);

  /// Retorna um Stream que emite a lista de cálculos
  /// toda vez que houver uma mudança no banco.
  Stream<List<Calculo>> executar() {
    return _repositorio.observarTodos();
  }
}
```

### Na FonteDeDadosLocal (interface atualizada)
```dart
abstract class FonteDeDadosLocal {
  Future<void> inicializar();
  Future<void> fechar();
  Future<int> inserirCalculo(Calculo calculo);
  Future<List<Calculo>> buscarTodosCalculos();
  Future<void> apagarTodosCalculos();

  /// NOVO (Observer): retorna stream que emite a lista atualizada
  /// sempre que o banco sofre uma alteração.
  Stream<List<Calculo>> observarTodosCalculos();
}
```

### Implementação no SQLite (simulação de stream)
```dart
/// SQLite não tem watch nativo como o Isar.
/// Solução: usamos um StreamController que nós mesmos alimentamos
/// após cada operação de escrita.
///
/// COMO FUNCIONA:
/// 1. Criamos um StreamController.broadcast (permite múltiplos listeners)
/// 2. Após cada insert ou delete, fazemos um SELECT * e jogamos no stream
/// 3. Quem estiver escutando (HistoricoCubit) recebe a lista atualizada
class FonteDeDadosSQLite implements FonteDeDadosLocal {
  final _controladorDeStream = StreamController<List<Calculo>>.broadcast();

  @override
  Stream<List<Calculo>> observarTodosCalculos() {
    return _controladorDeStream.stream;
  }

  Future<void> _notificarObservadores() async {
    final lista = await buscarTodosCalculos();
    _controladorDeStream.add(lista);
  }

  @override
  Future<int> inserirCalculo(Calculo calculo) async {
    final id = await _banco!.insert('calculos', { ... });
    await _notificarObservadores();  // Avisa quem estiver ouvindo!
    return id;
  }

  @override
  Future<void> apagarTodosCalculos() async {
    await _banco!.delete('calculos');
    await _notificarObservadores();  // Avisa quem estiver ouvindo!
  }
}
```

---

## 8. Padrão Adapter (Conversão Entidade ↔ Modelo)

```dart
/// Interface que define o contrato de conversão entre entidade e modelo.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Adapter                                  ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O Adapter converte a interface de uma classe para outra     ║
/// ║  interface que o cliente espera. Ele permite que classes      ║
/// ║  com interfaces incompatíveis trabalhem juntas.              ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Pense num adaptador de tomada. Seu notebook tem plug de     ║
/// ║  3 pinos, a tomada é de 2 pinos. O adaptador não muda       ║
/// ║  nem o notebook nem a tomada — ele traduz entre os dois.     ║
/// ║                                                              ║
/// ║  NESTE PROJETO:                                              ║
/// ║  A entidade Calculo (domínio) não conhece o formato do Isar  ║
/// ║  nem do SQLite. O Adapter traduz entre eles:                 ║
/// ║                                                              ║
/// ║  Calculo ←→ AdaptadorCalculoIsar ←→ ModeloCalculoIsar        ║
/// ║  Calculo ←→ AdaptadorCalculoSQLite ←→ Map<String, dynamic>  ║
/// ║                                                              ║
/// ║  SEM Adapter:                                                ║
/// ║    // Conversão espalhada pelo código, repetida em vários    ║
/// ║    // lugares, difícil de manter                             ║
/// ║    final modelo = ModeloCalculoIsar()                        ║
/// ║      ..operandoA = calculo.operandoA                        ║
/// ║      ..operandoB = calculo.operandoB; // Repetido 5 vezes!  ║
/// ║                                                              ║
/// ║  COM Adapter:                                                ║
/// ║    final modelo = adaptador.deEntidade(calculo); // 1 linha! ║
/// ║    final entidade = adaptador.paraEntidade(modelo); // Limpo ║
/// ╚══════════════════════════════════════════════════════════════╝
abstract class AdaptadorDeCalculo<T> {
  /// Converte um modelo do banco para a entidade do domínio.
  Calculo paraEntidade(T modelo);

  /// Converte uma entidade do domínio para o modelo do banco.
  T deEntidade(Calculo entidade);
}
```

### Implementação Isar
```dart
class AdaptadorCalculoIsar implements AdaptadorDeCalculo<ModeloCalculoIsar> {
  @override
  Calculo paraEntidade(ModeloCalculoIsar modelo) {
    return Calculo(
      id: modelo.id,
      operandoA: modelo.operandoA,
      operandoB: modelo.operandoB,
      operador: modelo.operador,
      resultado: modelo.resultado,
      dataHora: modelo.dataHora,
    );
  }

  @override
  ModeloCalculoIsar deEntidade(Calculo entidade) {
    return ModeloCalculoIsar()
      ..operandoA = entidade.operandoA
      ..operandoB = entidade.operandoB
      ..operador = entidade.operador
      ..resultado = entidade.resultado
      ..dataHora = entidade.dataHora;
  }
}
```

### Implementação SQLite
```dart
class AdaptadorCalculoSQLite implements AdaptadorDeCalculo<Map<String, dynamic>> {
  @override
  Calculo paraEntidade(Map<String, dynamic> mapa) {
    return Calculo(
      id: mapa['id'] as int,
      operandoA: mapa['operando_a'] as double,
      operandoB: mapa['operando_b'] as double,
      operador: mapa['operador'] as String,
      resultado: mapa['resultado'] as double,
      dataHora: DateTime.parse(mapa['data_hora'] as String),
    );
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
```

---

## 9. Padrão Builder (Construção Fluente)

```dart
/// Construtor fluente para criar objetos Calculo.
///
/// ╔══════════════════════════════════════════════════════════════╗
/// ║  PADRÃO DE DESIGN: Builder                                  ║
/// ╠══════════════════════════════════════════════════════════════╣
/// ║                                                              ║
/// ║  O QUE É?                                                    ║
/// ║  O Builder separa a construção de um objeto complexo da sua  ║
/// ║  representação final. Permite construir passo a passo, de    ║
/// ║  forma legível, com validação no final.                      ║
/// ║                                                              ║
/// ║  ANALOGIA:                                                   ║
/// ║  Pense em montar um sanduíche no Subway. Você não recebe     ║
/// ║  tudo pronto — vai escolhendo passo a passo:                 ║
/// ║  pão → proteína → queijo → vegetais → molho → pronto!       ║
/// ║                                                              ║
/// ║  SEM Builder (construtor longo e difícil de ler):            ║
/// ║    final c = Calculo(10, 5, '+', 15, DateTime.now());        ║
/// ║    // O que é 10? O que é 5? Difícil de entender!            ║
/// ║                                                              ║
/// ║  COM Builder (legível e com validação):                      ║
/// ║    final c = ConstrutorDeCalculo()                           ║
/// ║      .comOperandoA(10)                                       ║
/// ║      .comOperandoB(5)                                        ║
/// ║      .comOperador('+')                                       ║
/// ║      .comResultado(15)                                       ║
/// ║      .construir();                                           ║
/// ║                                                              ║
/// ║  BENEFÍCIOS:                                                 ║
/// ║  1. Código autodocumentado — cada campo tem nome explícito   ║
/// ║  2. Validação centralizada no construir()                    ║
/// ║  3. Campos opcionais ficam claros (não precisa passar null)  ║
/// ║  4. Imutabilidade — o Calculo final é imutável               ║
/// ╚══════════════════════════════════════════════════════════════╝
class ConstrutorDeCalculo {
  int? _id;
  double? _operandoA;
  double? _operandoB;
  String? _operador;
  double? _resultado;
  DateTime? _dataHora;

  ConstrutorDeCalculo comId(int id) { _id = id; return this; }
  ConstrutorDeCalculo comOperandoA(double valor) { _operandoA = valor; return this; }
  ConstrutorDeCalculo comOperandoB(double valor) { _operandoB = valor; return this; }
  ConstrutorDeCalculo comOperador(String operador) { _operador = operador; return this; }
  ConstrutorDeCalculo comResultado(double valor) { _resultado = valor; return this; }
  ConstrutorDeCalculo comDataHora(DateTime data) { _dataHora = data; return this; }

  /// Constrói o objeto Calculo final.
  /// Valida que todos os campos obrigatórios foram preenchidos.
  /// Lança exceção se algum campo estiver faltando.
  Calculo construir() {
    if (_operandoA == null) throw ArgumentError('operandoA é obrigatório');
    if (_operandoB == null) throw ArgumentError('operandoB é obrigatório');
    if (_operador == null) throw ArgumentError('operador é obrigatório');
    if (_resultado == null) throw ArgumentError('resultado é obrigatório');

    return Calculo(
      id: _id,
      operandoA: _operandoA!,
      operandoB: _operandoB!,
      operador: _operador!,
      resultado: _resultado!,
      dataHora: _dataHora ?? DateTime.now(),
    );
  }
}
```

---

## 10. Padrão Mediator (Comunicação entre Cubits)

```dart
/// Mediador central que distribui eventos entre Cubits.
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
/// ║  Pense numa torre de controle de aeroporto. Os aviões não    ║
/// ║  falam entre si — todos falam com a torre, e a torre         ║
/// ║  coordena quem pousa e quem decola.                          ║
/// ║                                                              ║
/// ║  SEM Mediator (Cubits se conhecem — ACOPLAMENTO):            ║
/// ║    class CalculadoraCubit {                                   ║
/// ║      final HistoricoCubit historicoCubit;  // Dependência!   ║
/// ║      final ConfiguracoesCubit configCubit; // Mais uma!      ║
/// ║                                                              ║
/// ║      void calcular() {                                       ║
/// ║        // ... faz o cálculo ...                              ║
/// ║        historicoCubit.recarregar();  // Acoplamento direto!  ║
/// ║      }                                                       ║
/// ║    }                                                         ║
/// ║                                                              ║
/// ║  COM Mediator (Cubits desacoplados):                         ║
/// ║    class CalculadoraCubit {                                   ║
/// ║      final MediadorDeEventos mediador;                       ║
/// ║                                                              ║
/// ║      void calcular() {                                       ║
/// ║        // ... faz o cálculo ...                              ║
/// ║        mediador.publicar(CalculoRealizado(calculo));         ║
/// ║        // Quem se inscreveu nesse evento será notificado!    ║
/// ║        // O CalculadoraCubit NÃO SABE quem está escutando.  ║
/// ║      }                                                       ║
/// ║    }                                                         ║
/// ║                                                              ║
/// ║  EVENTOS NESTE PROJETO:                                      ║
/// ║  - CalculoRealizado → HistoricoCubit recarrega a lista      ║
/// ║  - HistoricoLimpo → HistoricoCubit limpa a lista            ║
/// ║  - BancoDeDadosTrocado → Todos os Cubits reinicializam      ║
/// ╚══════════════════════════════════════════════════════════════╝

/// Classe base para todos os eventos do app.
abstract class EventoDoApp {}

class CalculoRealizado extends EventoDoApp {
  final Calculo calculo;
  CalculoRealizado(this.calculo);
}

class HistoricoLimpo extends EventoDoApp {}

class BancoDeDadosTrocado extends EventoDoApp {
  final TipoBancoDeDados novoTipo;
  BancoDeDadosTrocado(this.novoTipo);
}

/// O Mediador propriamente dito.
class MediadorDeEventos {
  /// Mapa de tipo de evento → lista de callbacks inscritos.
  final Map<Type, List<Function(EventoDoApp)>> _inscricoes = {};

  /// Inscreve um callback para um tipo de evento.
  /// Retorna uma função para cancelar a inscrição.
  Function() inscrever<T extends EventoDoApp>(void Function(T) callback) {
    final tipo = T;
    _inscricoes.putIfAbsent(tipo, () => []);
    final wrapper = (EventoDoApp e) => callback(e as T);
    _inscricoes[tipo]!.add(wrapper);

    // Retorna função para cancelar a inscrição
    return () => _inscricoes[tipo]!.remove(wrapper);
  }

  /// Publica um evento. Todos os inscritos naquele tipo serão notificados.
  void publicar(EventoDoApp evento) {
    final callbacks = _inscricoes[evento.runtimeType];
    if (callbacks != null) {
      for (final callback in callbacks) {
        callback(evento);
      }
    }
  }
}
```

### Uso nos Cubits
```dart
/// CalculadoraCubit PUBLICA eventos:
class CalculadoraCubit extends Cubit<CalculadoraEstado> {
  final MediadorDeEventos _mediador;

  void aoCalcular(Calculo calculo) {
    // Após calcular com sucesso, avisa quem estiver interessado
    _mediador.publicar(CalculoRealizado(calculo));
  }
}

/// HistoricoCubit ESCUTA eventos:
class HistoricoCubit extends Cubit<HistoricoEstado> {
  final MediadorDeEventos _mediador;
  late final Function() _cancelarInscricao;

  HistoricoCubit(this._mediador, ...) {
    // Se inscreve para saber quando um cálculo novo é feito
    _cancelarInscricao = _mediador.inscrever<CalculoRealizado>((evento) {
      recarregarHistorico();  // Atualiza a lista automaticamente!
    });
  }

  @override
  Future<void> close() {
    _cancelarInscricao();  // Limpa a inscrição ao destruir o Cubit
    return super.close();
  }
}

/// ConfiguracoesCubit PUBLICA quando o banco é trocado:
class ConfiguracoesCubit extends Cubit<ConfiguracoesEstado> {
  final MediadorDeEventos _mediador;

  Future<void> trocarBanco(TipoBancoDeDados novoTipo) async {
    await _gerenciadorDeBanco.trocar(novoTipo);
    _mediador.publicar(BancoDeDadosTrocado(novoTipo));
    // HistoricoCubit pode escutar isso e recarregar do novo banco!
  }
}
```

---

## 11. Casos de Uso

### RealizarCalculo (`realizar_calculo.dart`)
```dart
/// Caso de Uso: Realizar um cálculo e salvar no histórico.
///
/// CAMADA: Domínio — orquestra as regras de negócio.
///
/// PRINCÍPIO: SRP — faz UMA COISA: coordenar "calcular → salvar".
/// PRINCÍPIO: DIP — depende da INTERFACE, não da implementação.
///
/// FLUXO:
/// 1. Recebe operandoA, operador, operandoB
/// 2. Busca a operação no registroDeOperacoes (Strategy)
/// 3. Executa a operação
/// 4. Se sucesso: usa ConstrutorDeCalculo (Builder) para criar entidade
/// 5. Salva no repositório
/// 6. Retorna o Calculo completo
class RealizarCalculo {
  final RepositorioDeCalculos _repositorio;

  RealizarCalculo(this._repositorio);

  Future<Resultado<Calculo>> executar({
    required double operandoA,
    required String operador,
    required double operandoB,
  }) async {
    // 1. Busca a estratégia de cálculo
    final operacao = registroDeOperacoes[operador];
    if (operacao == null) {
      return Falha('Operador desconhecido: $operador');
    }

    // 2. Executa a operação (Strategy)
    final resultadoOperacao = operacao.executar(operandoA, operandoB);
    if (resultadoOperacao is Falha) {
      return resultadoOperacao;
    }

    // 3. Constrói a entidade Calculo (Builder)
    final calculo = ConstrutorDeCalculo()
        .comOperandoA(operandoA)
        .comOperandoB(operandoB)
        .comOperador(operador)
        .comResultado((resultadoOperacao as Sucesso).valor)
        .construir();

    // 4. Salva no repositório (DIP — não sabe se é Isar ou SQLite)
    await _repositorio.salvar(calculo);

    return Sucesso(calculo);
  }
}
```

---

## 12. Banco de Dados — Troca em Tempo de Execução

### Interface (`fonte_de_dados_local.dart`)
```dart
/// Interface para QUALQUER banco de dados local.
///
/// PRINCÍPIO: DIP — o repositório depende DESTA interface.
///
/// ANALOGIA: Carregador universal de celular.
/// O contrato é: fornecer 5V via USB-C.
/// Não importa se vem da tomada, powerbank ou painel solar.
abstract class FonteDeDadosLocal {
  Future<void> inicializar();
  Future<void> fechar();
  Future<int> inserirCalculo(Calculo calculo);
  Future<List<Calculo>> buscarTodosCalculos();
  Future<void> apagarTodosCalculos();
  Stream<List<Calculo>> observarTodosCalculos();  // Observer
}
```

### Implementação Isar
```dart
/// SOBRE O ISAR:
/// - Banco NoSQL orientado a objetos, feito para Flutter
/// - Não usa SQL — dados salvos como objetos Dart diretamente
/// - Usa anotações (@collection, @Id) para definir schema
/// - Suporte nativo a streams (watch) — perfeito para Observer
class FonteDeDadosIsar implements FonteDeDadosLocal {
  Isar? _isar;
  final AdaptadorCalculoIsar _adaptador = AdaptadorCalculoIsar();  // Adapter

  @override
  Future<int> inserirCalculo(Calculo calculo) async {
    return await _isar!.writeTxn(() async {
      final modelo = _adaptador.deEntidade(calculo);  // Adapter em ação!
      return await _isar!.modeloCalculoIsars.put(modelo);
    });
  }

  @override
  Stream<List<Calculo>> observarTodosCalculos() {
    // Isar tem watch NATIVO — Observer de graça!
    return _isar!.modeloCalculoIsars
        .where()
        .sortByDataHoraDesc()
        .watch(fireImmediately: true)
        .map((modelos) => modelos.map(_adaptador.paraEntidade).toList());
  }
}
```

### Implementação SQLite
```dart
/// SOBRE O SQLITE:
/// - Banco relacional (SQL), o mais usado do mundo
/// - Usa comandos SQL: CREATE TABLE, INSERT, SELECT, DELETE
///
/// DIFERENÇA PARA O ISAR:
/// ┌──────────────┬──────────────────────┬─────────────────────────┐
/// │              │ Isar                 │ SQLite                  │
/// ├──────────────┼──────────────────────┼─────────────────────────┤
/// │ Tipo         │ NoSQL (objetos)      │ SQL (tabelas)           │
/// │ Schema       │ Anotações Dart       │ CREATE TABLE (SQL)      │
/// │ Inserir      │ collection.put()     │ INSERT INTO tabela ...  │
/// │ Buscar       │ collection.where()   │ SELECT * FROM tabela    │
/// │ Observer     │ Nativo (watch)       │ Simulado (StreamCtrl)   │
/// └──────────────┴──────────────────────┴─────────────────────────┘
class FonteDeDadosSQLite implements FonteDeDadosLocal {
  Database? _banco;
  final AdaptadorCalculoSQLite _adaptador = AdaptadorCalculoSQLite();  // Adapter
  final _controlador = StreamController<List<Calculo>>.broadcast();

  @override
  Future<void> inicializar() async {
    _banco = await openDatabase(
      join(diretorioDoApp, 'calculadora.db'),
      version: 1,
      onCreate: (banco, versao) async {
        await banco.execute('''
          CREATE TABLE calculos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            operando_a REAL NOT NULL,
            operando_b REAL NOT NULL,
            operador TEXT NOT NULL,
            resultado REAL NOT NULL,
            data_hora TEXT NOT NULL
          )
        ''');
      },
    );
  }

  @override
  Future<int> inserirCalculo(Calculo calculo) async {
    final id = await _banco!.insert('calculos', _adaptador.deEntidade(calculo));
    await _notificarObservadores();
    return id;
  }

  @override
  Stream<List<Calculo>> observarTodosCalculos() => _controlador.stream;

  Future<void> _notificarObservadores() async {
    final lista = await buscarTodosCalculos();
    _controlador.add(lista);
  }
}
```

### Mecanismo de Troca (GerenciadorDeBanco)
```dart
/// Quando o usuário troca o banco na tela de configurações:
///
/// FLUXO:
/// 1. Usuário toca no Switch (Isar ↔ SQLite)
/// 2. ConfiguracoesCubit → GerenciadorDeBanco.trocar(novoTipo)
/// 3. GerenciadorDeBanco:
///    a. fonteDeDadosAtual.fechar()
///    b. Cria nova instância (Isar ou SQLite)
///    c. novaFonte.inicializar()
///    d. Re-registra no GetIt
/// 4. ConfiguracoesCubit publica BancoDeDadosTrocado via Mediator
/// 5. HistoricoCubit escuta e recarrega do novo banco
///
/// Os dados NÃO migram entre bancos (proposital para aprendizado).
class GerenciadorDeBanco { ... }
```

---

## 13. Injeção de Dependência

```dart
/// O QUE É INJEÇÃO DE DEPENDÊNCIA?
///
/// Em vez de uma classe CRIAR suas dependências:
///   class RealizarCalculo {
///     final repo = RepositorioDeCalculosImpl(FonteDeDadosSQLite()); // ERRADO!
///   }
///
/// Ela RECEBE de fora:
///   class RealizarCalculo {
///     final RepositorioDeCalculos repo; // Recebe pela interface!
///     RealizarCalculo(this.repo);
///   }
///
/// BENEFÍCIOS:
/// 1. Trocar implementação é trivial (Isar ↔ SQLite)
/// 2. Nos testes, injetamos Mock
/// 3. Classes ficam desacopladas
final getIt = GetIt.instance;

Future<void> configurarDependencias() async {
  // ─── Mediator (singleton único para todo o app) ───
  getIt.registerSingleton<MediadorDeEventos>(MediadorDeEventos());

  // ─── Fontes de Dados (Isar ou SQLite baseado na config) ───
  final tipoAtivo = await lerTipoBancoAtivo();
  final fonte = tipoAtivo == TipoBancoDeDados.isar
      ? FonteDeDadosIsar()
      : FonteDeDadosSQLite();
  await fonte.inicializar();
  getIt.registerSingleton<FonteDeDadosLocal>(fonte);

  // ─── Repositórios ───
  getIt.registerSingleton<RepositorioDeCalculos>(
    RepositorioDeCalculosImpl(getIt()),
  );

  // ─── Casos de Uso ───
  getIt.registerFactory(() => RealizarCalculo(getIt()));
  getIt.registerFactory(() => BuscarHistorico(getIt()));
  getIt.registerFactory(() => ObservarHistorico(getIt()));
  getIt.registerFactory(() => LimparHistorico(getIt()));

  // ─── Cubits ───
  getIt.registerFactory(() => CalculadoraCubit(
    realizarCalculo: getIt(),
    mediador: getIt(),
  ));
  getIt.registerFactory(() => HistoricoCubit(
    observarHistorico: getIt(),
    limparHistorico: getIt(),
    mediador: getIt(),
  ));
}
```

---

## 14. Estados do Cubit

```dart
/// O QUE É UM CUBIT?
/// Gerenciador de estado simplificado (flutter_bloc).
/// Recebe AÇÕES (métodos) → emite ESTADOS (objetos imutáveis) → UI reage.
///
/// POR QUE sealed class?
/// O compilador verifica se tratamos TODOS os estados.
/// Se adicionarmos um novo estado, o Dart avisa onde falta tratar.
sealed class CalculadoraEstado extends Equatable { }

class CalculadoraInicial extends CalculadoraEstado { }

class CalculadoraDigitando extends CalculadoraEstado {
  final String textoVisor;
  final double? operandoA;
  final String? operadorSelecionado;
  final bool podeDesfazer;    // NOVO — habilita/desabilita botão ↩
  final bool podeRefazer;     // NOVO — habilita/desabilita botão ↪
}

class CalculadoraResultado extends CalculadoraEstado {
  final Calculo calculo;
  final bool podeDesfazer;
  final bool podeRefazer;
}

class CalculadoraErro extends CalculadoraEstado {
  final String mensagem;
}
```

---

## 15. Telas do App

### Tela da Calculadora (atualizada com undo/redo)
```
┌────────────────────────────────┐
│  ☰                        ⚙️   │  ← Menu (histórico) e Configurações
├────────────────────────────────┤
│                                │
│                         42.0   │  ← Visor (resultado)
│  10 × 4 + 2 =                 │  ← Expressão
├────────────────────────────────┤
│   ↩    │   ↪   │   C   │  ⌫   │  ← NOVO: Desfazer, Refazer, Limpar, Apagar
├────────┼───────┼───────┼──────┤
│   7    │   8   │   9   │  ÷   │
├────────┼───────┼───────┼──────┤
│   4    │   5   │   6   │  ×   │
├────────┼───────┼───────┼──────┤
│   1    │   2   │   3   │  -   │
├────────┼───────┼───────┼──────┤
│   0           │   .   │  +   │
├───────────────┼───────┼──────┤
│               =               │
└────────────────────────────────┘
```

### Tela de Histórico (atualiza em tempo real via Observer)
```
┌────────────────────────────────┐
│  ←  Histórico          🗑️      │
├────────────────────────────────┤
│  🟢 Atualização em tempo real  │  ← Indicador visual do Observer
├────────────────────────────────┤
│  10 × 4 + 2 = 42.0            │
│  19/04/2026 14:32              │
├────────────────────────────────┤
│  100 ÷ 3 = 33.33              │
│  19/04/2026 14:30              │
├────────────────────────────────┤
│  7 + 8 = 15.0                 │
│  19/04/2026 14:28              │
└────────────────────────────────┘
```

### Tela de Configurações
```
┌────────────────────────────────┐
│  ←  Configurações              │
├────────────────────────────────┤
│                                │
│  Banco de Dados                │
│  ┌────────────────────────────┐│
│  │ ○ Isar Database            ││
│  │   NoSQL, orientado a       ││
│  │   objetos. Streams nativos.││
│  ├────────────────────────────┤│
│  │ ● SQLite                   ││  ← Selecionado
│  │   SQL relacional.          ││
│  │   O mais usado do mundo.   ││
│  └────────────────────────────┘│
│                                │
│  ⚠️ Ao trocar o banco, o       │
│  histórico anterior fica       │
│  no banco antigo.              │
│                                │
│  Depuração                     │
│  ┌────────────────────────────┐│
│  │ Log de operações    [ON]   ││  ← Liga/desliga Decorator de log
│  └────────────────────────────┘│
└────────────────────────────────┘
```

---

## 16. Testes Unitários — Estratégia Completa

### Testes das Operações (Strategy)
```dart
group('Divisao', () {
  final divisao = Divisao();

  test('deve retornar 5.0 quando dividir 10 por 2', () { ... });
  test('deve retornar Falha quando divisor é zero', () { ... });
  test('deve lidar com decimais de alta precisão (1/3)', () { ... });
  test('deve retornar 0 quando dividendo é zero', () { ... });
  test('deve lidar com números negativos', () { ... });
  test('deve retornar Falha para overflow (maxFinite / 0.0001)', () { ... });
});
```

### Testes do Decorator
```dart
group('OperacaoComLog', () {
  test('deve retornar o mesmo resultado que a operação interna', () {
    // O Decorator NÃO deve alterar o resultado — só adicionar log.
    final soma = Soma();
    final somaComLog = OperacaoComLog(soma);
    expect(somaComLog.executar(2, 3), equals(soma.executar(2, 3)));
  });

  test('deve manter símbolo e nome da operação interna', () {
    final soma = OperacaoComLog(Soma());
    expect(soma.simbolo, equals('+'));
    expect(soma.nome, equals('Soma'));
  });
});
```

### Testes do Command (undo/redo)
```dart
group('HistoricoDeComandos', () {
  test('deve desfazer o último comando', () {
    // Digita "5", depois "3" → visor mostra "53"
    // Desfaz → visor mostra "5"
  });

  test('deve refazer um comando desfeito', () {
    // Digita "5", "3" → desfaz → refaz → visor mostra "53"
  });

  test('deve limpar pilha de refazer ao executar novo comando', () {
    // Digita "5" → desfaz → digita "7" → refazer NÃO deve funcionar
    // (o "5" foi substituído pelo "7")
  });

  test('desfazer com pilha vazia não deve alterar estado', () { ... });
  test('refazer com pilha vazia não deve alterar estado', () { ... });
});
```

### Testes do Builder
```dart
group('ConstrutorDeCalculo', () {
  test('deve construir Calculo com todos os campos', () { ... });
  test('deve usar DateTime.now() quando dataHora não informado', () { ... });
  test('deve lançar erro quando operandoA não informado', () { ... });
  test('deve lançar erro quando resultado não informado', () { ... });
});
```

### Testes do Adapter
```dart
group('AdaptadorCalculoSQLite', () {
  test('deve converter Calculo para Map e vice-versa sem perda', () {
    // ROUND-TRIP: Calculo → Map → Calculo deve ser idêntico
    final original = Calculo(...);
    final mapa = adaptador.deEntidade(original);
    final reconstruido = adaptador.paraEntidade(mapa);
    expect(reconstruido, equals(original));
  });
});
```

### Testes do Mediator
```dart
group('MediadorDeEventos', () {
  test('deve notificar inscritos quando evento é publicado', () {
    final mediador = MediadorDeEventos();
    Calculo? recebido;
    mediador.inscrever<CalculoRealizado>((e) => recebido = e.calculo);

    mediador.publicar(CalculoRealizado(calculo));
    expect(recebido, equals(calculo));
  });

  test('deve parar de notificar após cancelar inscrição', () {
    final cancelar = mediador.inscrever<CalculoRealizado>((e) => ...);
    cancelar();  // Cancela
    mediador.publicar(CalculoRealizado(calculo));
    // Não deve ter sido notificado
  });

  test('não deve notificar inscritos de outros tipos de evento', () {
    // Inscrito em CalculoRealizado NÃO deve receber HistoricoLimpo
  });
});
```

### Testes do Observer (Stream)
```dart
group('ObservarHistorico', () {
  test('deve emitir lista atualizada após inserção', () async {
    // Inscreve no stream
    final stream = fonte.observarTodosCalculos();
    // Insere um cálculo
    await fonte.inserirCalculo(calculo);
    // Verifica que o stream emitiu a lista com 1 item
    await expectLater(stream, emits(hasLength(1)));
  });
});
```

---

## 17. Testes E2E com Appium (Page Object Model)

### PaginaCalculadora (atualizada com undo/redo)
```python
class PaginaCalculadora:
    VISOR = 'visor_calculadora'
    BOTAO_IGUAL = 'botao_igual'
    BOTAO_LIMPAR = 'botao_limpar'
    BOTAO_DESFAZER = 'botao_desfazer'    # NOVO
    BOTAO_REFAZER = 'botao_refazer'      # NOVO

    def tocar_numero(self, numero: int): ...
    def tocar_operador(self, operador: str): ...
    def tocar_igual(self): ...
    def tocar_desfazer(self): ...          # NOVO
    def tocar_refazer(self): ...           # NOVO
    def obter_texto_visor(self) -> str: ...
    def calcular(self, a, op, b) -> str: ...
```

### Testes de undo/redo
```python
class TestDesfazerRefazer:
    def test_desfazer_ultimo_digito(self, calculadora):
        """Digita 53, desfaz → visor mostra 5."""
        calculadora.tocar_numero(5)
        calculadora.tocar_numero(3)
        calculadora.tocar_desfazer()
        assert calculadora.obter_texto_visor() == '5'

    def test_refazer_apos_desfazer(self, calculadora):
        """Digita 53, desfaz, refaz → visor mostra 53."""
        calculadora.tocar_numero(5)
        calculadora.tocar_numero(3)
        calculadora.tocar_desfazer()
        calculadora.tocar_refazer()
        assert calculadora.obter_texto_visor() == '53'
```

---

## 18. Pacotes (pubspec.yaml)

```yaml
dependencies:
  flutter_bloc: ^8.1.0        # Gerenciamento de estado (Cubit)
  get_it: ^7.6.0              # Injeção de dependência
  equatable: ^2.0.5           # Comparação de objetos por valor
  isar: ^3.1.0                # Banco NoSQL
  isar_flutter_libs: ^3.1.0   # Binários nativos do Isar
  sqflite: ^2.3.0             # SQLite para Android
  sqflite_common_ffi: ^2.3.0  # SQLite para Windows/Linux/macOS
  shared_preferences: ^2.2.0  # Persistir configurações simples
  path_provider: ^2.1.0       # Diretório de documentos do app
  path: ^1.8.0                # Manipulação de caminhos de arquivo
  intl: ^0.19.0               # Formatação de data/hora

dev_dependencies:
  flutter_test:
    sdk: flutter
  mocktail: ^1.0.0            # Mocks para testes
  bloc_test: ^9.1.0           # Testes de Cubit/Bloc
  isar_generator: ^3.1.0      # Gerador de código do Isar
  build_runner: ^2.4.0        # Executor de geradores de código
```

---

## 19. Ordem de Implementação

| Etapa | O que | Padrões envolvidos |
|-------|-------|-------------------|
| 1 | Criar projeto Flutter + pubspec.yaml | — |
| 2 | Núcleo: erros, Resultado, tema | Result/Either |
| 3 | Entidade Calculo + ConstrutorDeCalculo | **Builder** |
| 4 | Operações (Soma, Subtracao, Multiplicacao, Divisao) | **Strategy** |
| 5 | OperacaoComLog + registro de operações | **Decorator**, Registry |
| 6 | Testes unitários: operações + builder + decorator | — |
| 7 | Comandos (Digitar, Calcular, Limpar) + HistoricoDeComandos | **Command** |
| 8 | Testes unitários: comandos + undo/redo | — |
| 9 | Interface do repositório + casos de uso | Repository, DIP |
| 10 | Testes unitários: casos de uso (com mock) | — |
| 11 | MediadorDeEventos + eventos do app | **Mediator**, **Observer** |
| 12 | Testes unitários: mediador | — |
| 13 | Adaptadores (Isar + SQLite) | **Adapter** |
| 14 | Modelos de banco (Isar + SQLite) | DTO |
| 15 | DataSources (Isar + SQLite) com streams | Observer |
| 16 | Testes unitários: adaptadores + datasources (banco em memória) | — |
| 17 | Repositório impl + injeção de dependência | DI, Service Locator |
| 18 | Feature Configurações (domínio → dados → apresentação) | — |
| 19 | Cubit da calculadora (usa Command + Mediator) | BLoC/Cubit |
| 20 | Cubit do histórico (usa Observer + Mediator) | BLoC/Cubit |
| 21 | Testes unitários: cubits | — |
| 22 | Widgets e páginas (calculadora + histórico + configurações) | — |
| 23 | Testes de widget | — |
| 24 | Tema e polimento visual | — |
| 25 | Testes E2E Appium | **Page Object Model** |

---

## 20. Verificação Final

- [ ] `flutter test` — todos os testes unitários e de widget passam
- [ ] `flutter run -d windows` — app abre e funciona no Windows
- [ ] `flutter run -d <emulador>` — app abre e funciona no Android
- [ ] Operações: 2+3=5, 10-4=6, 3×7=21, 8÷2=4
- [ ] Divisão por zero mostra erro no visor (sem crash)
- [ ] Desfazer (↩) reverte a última ação
- [ ] Refazer (↪) reaplicar a ação desfeita
- [ ] Histórico atualiza em tempo real (Observer) ao calcular
- [ ] Limpar histórico remove todos os itens
- [ ] Trocar de Isar para SQLite funciona sem crash
- [ ] Após trocar banco: calcular → verificar que salvou no banco novo
- [ ] Ligar/desligar log de operações na tela de configurações (Decorator)
- [ ] Testes Appium passam no emulador Android
- [ ] Código comentado com explicações de cada padrão e princípio SOLID
