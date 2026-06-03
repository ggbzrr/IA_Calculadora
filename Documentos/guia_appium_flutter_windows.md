# Guia Completo: Appium + Flutter Windows Desktop
## Projeto: Calculadora Flutter — Testes E2E com WinAppDriver

**Data de elaboração:** 2026-04-21  
**Ambiente validado:** Windows 11 Pro 10.0.26200  
**Status no momento da escrita:** 19/19 testes E2E passando

---

## ÍNDICE

1. [Versões do Ambiente](#1-versões-do-ambiente)
2. [Como Montar o Ambiente do Zero](#2-como-montar-o-ambiente-do-zero)
3. [Como Iniciar o Ambiente para Rodar Testes](#3-como-iniciar-o-ambiente-para-rodar-testes)
4. [Diretrizes para o Claude Code](#4-diretrizes-para-o-claude-code)
5. [Lições Aprendidas — Problemas Encontrados e Soluções](#5-lições-aprendidas--problemas-encontrados-e-soluções)
6. [Estrutura dos Testes](#6-estrutura-dos-testes)
7. [Checklist de Recuperação Pós-Formatação](#7-checklist-de-recuperação-pós-formatação)

---

## 1. Versões do Ambiente

| Componente | Versão | Observação |
|---|---|---|
| Windows | 11 Pro 10.0.26200 | Developer Mode habilitado |
| Node.js | 24.15.0 | Necessário para o Appium |
| npm | 11.12.1 | |
| Appium | 3.3.0 | `npm install -g appium` |
| appium-windows-driver | 5.1.10 | `appium driver install windows` |
| WinAppDriver | 1.2.1 | Instalado em `C:\Program Files (x86)\Windows Application Driver\` |
| Python | 3.12.10 | Instalado em `C:\Users\ggbzr\AppData\Local\Programs\Python\Python312\` |
| Appium-Python-Client | 5.3.1 | `pip install Appium-Python-Client` |
| selenium | 4.43.0 | Instalado junto com Appium-Python-Client |
| pytest | 9.0.3 | `pip install pytest pytest-html pytest-metadata` |
| Flutter | 3.41.6 | channel stable |
| Dart | 3.11.4 | |

---

## 2. Como Montar o Ambiente do Zero

### 2.1 Pré-requisitos do Sistema

**Habilitar Developer Mode no Windows 11:**
```
Configurações → Sistema → Para Desenvolvedores → Modo de Desenvolvedor → ON
```
> **CRÍTICO:** Sem isso, o WinAppDriver não consegue automatizar apps no Windows 11.
> Alternativa: executar o WinAppDriver como Administrador (menos conveniente).

### 2.2 Instalar WinAppDriver

1. Baixar WinAppDriver 1.2.1 em:  
   `https://github.com/microsoft/WinAppDriver/releases`
2. Instalar normalmente (setup .msi)
3. Caminho padrão: `C:\Program Files (x86)\Windows Application Driver\WinAppDriver.exe`

> **NOTA:** O WinAppDriver **não roda diretamente** nos testes. Quem o gerencia é o
> `appium-windows-driver`. Você só precisa que o executável esteja instalado no disco.

### 2.3 Instalar Node.js e Appium

```powershell
# 1. Instalar Node.js LTS (https://nodejs.org)

# 2. Instalar Appium globalmente
npm install -g appium

# 3. Instalar o driver Windows para Appium
appium driver install windows

# 4. Configurar o caminho do WinAppDriver para o Appium
# (Variável de ambiente permanente — definir em Configurações do Sistema)
# Nome: APPIUM_WAD_PATH
# Valor: C:\Program Files (x86)\Windows Application Driver\WinAppDriver.exe
```

**Definir variável de ambiente permanente via PowerShell (como Admin):**
```powershell
[System.Environment]::SetEnvironmentVariable(
    "APPIUM_WAD_PATH",
    "C:\Program Files (x86)\Windows Application Driver\WinAppDriver.exe",
    "Machine"
)
```

### 2.4 Instalar Python e Dependências

```powershell
# 1. Instalar Python 3.12 (https://www.python.org/downloads/)
# Marcar "Add Python to PATH" durante instalação

# 2. Instalar dependências Python
pip install Appium-Python-Client pytest pytest-html pytest-metadata
```

### 2.5 Instalar Flutter

```powershell
# 1. Baixar Flutter SDK (https://docs.flutter.dev/get-started/install/windows)
# Extrair para C:\flutter (sem espaços no caminho)

# 2. Adicionar C:\flutter\bin ao PATH do sistema

# 3. Verificar instalação
flutter doctor
```

---

## 3. Como Iniciar o Ambiente para Rodar Testes

### 3.1 Compilar o App

```powershell
cd C:\Users\ggbzr\Documents\Projetos\IA_Calculadora\calculadora
flutter build windows --release
```

O executável fica em:  
`build\windows\x64\runner\Release\calculadora.exe`

### 3.2 Iniciar o Appium

Abrir um terminal separado e manter aberto:
```powershell
# Opção 1: Usando o .bat do projeto
C:\Users\ggbzr\Documents\Projetos\IA_Calculadora\appium_testes\iniciar_appium.bat

# Opção 2: Manualmente
set APPIUM_WAD_PATH=C:\Program Files (x86)\Windows Application Driver\WinAppDriver.exe
appium --log-level warn
```

> Manter este terminal aberto durante toda a execução dos testes.

### 3.3 Rodar os Testes

```powershell
cd C:\Users\ggbzr\Documents\Projetos\IA_Calculadora\appium_testes
python -m pytest testes/ -v
```

**Ou usando o Python pelo caminho completo (se `python` não estiver no PATH do bash):**
```powershell
C:\Users\ggbzr\AppData\Local\Programs\Python\Python312\python.exe -m pytest testes/ -v
```

---

## 4. Diretrizes para o Claude Code

> **Para:** Claude que não conhece o projeto e vai trabalhar com Appium + Flutter Windows.

### 4.1 Contexto da Arquitetura de Testes

O projeto usa **Appium 3.x + appium-windows-driver + WinAppDriver 1.2.1** para testar
um app Flutter compilado como executável Windows (`.exe`).

**Fluxo de execução dos testes:**
```
pytest → conftest.py → Popen(calculadora.exe) → EnumWindows(HWND) → 
Appium Server → appium-windows-driver → WinAppDriver → UIA → Flutter
```

### 4.2 Problema Fundamental: Flutter + WinAppDriver

**O Flutter no Windows NÃO expõe elementos nativos Win32.**  
O Flutter renderiza tudo via DirectX/OpenGL dentro de um `Pane` chamado `FLUTTERVIEW`.  
O WinAppDriver só enxerga os widgets Flutter através da **API de Acessibilidade UIA**
(UI Automation), que o Flutter ativa automaticamente quando detecta um cliente UIA
conectado (que é o próprio WinAppDriver ao fazer a sessão).

**Consequência:** Logo após conectar ao app, o WinAppDriver pode retornar uma árvore
vazia com apenas `FLUTTERVIEW`. É necessário aguardar ~2-3 segundos após a conexão
para a árvore de semântica ser populada.

**O `conftest.py` já trata isso** com a função `_aguardar_elementos_flutter()`.

### 4.3 Problema: MainWindowHandle = 0 no Flutter

O Flutter no Windows tem `MainWindowHandle = 0` — isso impede o WinAppDriver de
encontrar a janela quando você usa a capability `appium:app` (que tenta abrir e
localizar via MainWindowHandle).

**Solução implementada:** Lançar o app manualmente com `subprocess.Popen`, depois
usar EnumWindows via PowerShell para encontrar o HWND da classe `FLUTTER_RUNNER_WIN32_WINDOW`,
e conectar ao app já aberto usando a capability `appium:appTopLevelWindow` com o HWND.

**NÃO usar:** `appium:app` → causa "Failed to locate opened application window".

```python
# ERRADO
opts.set_capability("appium:app", EXE_PATH)

# CORRETO
proc = subprocess.Popen([EXE_PATH])
hwnd = _encontrar_hwnd(proc.pid)  # EnumWindows via PowerShell
opts.set_capability("appium:appTopLevelWindow", hwnd)
```

### 4.4 Locators — O que Funciona e o que NÃO Funciona

O WinAppDriver **não suporta** XPath `starts-with()`. Usar `contains()`.

| Locator | Suportado | Exemplo |
|---|---|---|
| `By.NAME` exato | ✅ | `By.NAME, 'botao_limpar\nC'` |
| `XPATH contains(@Name)` | ✅ | `//*[contains(@Name, "botao_limpar")]` |
| `XPATH @Name=` com valor exato | ✅ | `//*[@Name="botao_limpar\nC"]` |
| `XPATH starts-with(@Name)` | ❌ | Retorna 404 |
| `AppiumBy.ACCESSIBILITY_ID` | ❌ | Não funciona com Flutter Windows |
| `By.NAME` parcial (sem newline) | ❌ | Precisa ser o Name completo |

**Formato do Name dos elementos Flutter:**  
O Flutter expõe o `Semantics(label: 'botao_limpar')` como:
```
Name = "botao_limpar\nC"  (label + newline + rótulo visível)
```
O visor expõe como:
```
Name = "visor_calculadora\n0"  (label + newline + valor atual)
```

### 4.5 Como Declarar Elementos no Flutter para o Appium

No código Flutter, use o widget `Semantics` com `label` único e estável:

```dart
Semantics(
  label: 'botao_limpar',  // Este label vira o prefixo do Name no WinAppDriver
  button: true,
  child: GestureDetector(...)
)
```

O `label` do Semantics + `\n` + texto visível = `Name` no WinAppDriver.

### 4.6 Ordem de Operações no conftest.py

A ordem importa:
1. Matar processo anterior (`Stop-Process`)
2. Aguardar 2s para liberação de recursos
3. `Popen` do executável
4. Aguardar 4-5s para Flutter renderizar primeiro frame
5. EnumWindows para achar o HWND
6. Criar sessão Appium com `appTopLevelWindow`
7. **Aguardar ~3s** para Flutter popular a árvore UIA
8. Só então o teste começa a interagir

### 4.7 Executar Python nos Testes

O bash do Claude Code no WSL/Git Bash pode não ter o Python do Windows no PATH.  
Usar o caminho completo:
```bash
"C:\Users\ggbzr\AppData\Local\Programs\Python\Python312\python.exe" -m pytest testes/ -v
```

### 4.8 Verificar se o Appium está Rodando

```powershell
netstat -ano | findstr ':4723'
# Se retornar LISTENING, está ok
```

---

## 5. Lições Aprendidas — Problemas Encontrados e Soluções

### Problema 1: App não abre (janela não aparece)

**Causa:** O Flutter só mostra a janela após renderizar o primeiro frame
(`SetNextFrameCallback` em `flutter_window.cpp`). Se o app crasha antes disso,
a janela nunca aparece — parece que não abriu nada.

**Causa raiz neste projeto:** O usuário havia trocado para Isar nas configurações.
O `SharedPreferences` persistiu essa escolha. Na próxima abertura, o DI tentou
abrir o banco Isar com schema incompatível (o `.g.dart` foi escrito manualmente,
não gerado pelo `build_runner`) → unhandled exception → crash silencioso.

**Solução implementada:**
- Try/catch na inicialização do banco no `injecao_de_dependencias.dart`
- Se falhar: fallback automático para SQLite e persiste a escolha

```dart
try {
  await fonteDeDados.inicializar();
} catch (_) {
  fonteDeDados = FonteDeDadosSQLite();
  await fonteDeDados.inicializar();
  await getIt<RepositorioDeConfiguracoes>().salvar(
    config.copiarCom(tipoBancoAtivo: TipoBancoDeDados.sqlite),
  );
}
```

**Como diagnosticar:** Se o app não abre, rodar pelo terminal para ver o erro:
```powershell
.\calculadora.exe
```

### Problema 2: Arquivos de banco em pasta errada

**Causa:** `getApplicationDocumentsDirectory()` no Windows retorna `C:\Users\{user}\Documents\`
(raiz dos Documentos), não uma subpasta do app.

**Sintoma:** Arquivos `calculadora_isar.isar` e `calculadora_sqlite.db` aparecendo
soltos na pasta Documentos.

**Solução:** Criar subpasta dedicada:

```dart
final dir = await getApplicationDocumentsDirectory();
final dbDir = Directory(join(dir.path, 'calculadora_app', 'db'));
if (!await dbDir.exists()) await dbDir.create(recursive: true);
// Usar dbDir.path em vez de dir.path
```

Os bancos ficam em: `C:\Users\{user}\Documents\calculadora_app\db\`

### Problema 3: "Failed to locate opened application window"

**Causa:** WinAppDriver não consegue encontrar a janela Flutter porque
`MainWindowHandle = 0` em apps Flutter.

**Solução:** Não usar capability `appium:app`. Lançar o app manualmente e encontrar
o HWND via EnumWindows, então usar `appium:appTopLevelWindow`.

### Problema 4: starts-with() não funciona no XPath

**Causa:** WinAppDriver 1.2.x tem suporte limitado a XPath. `starts-with()` retorna 404.

**Solução:** Usar `contains()` em todos os locators do Page Object.

```python
# ERRADO
'//*[starts-with(@Name, "botao_limpar")]'

# CORRETO
'//*[contains(@Name, "botao_limpar")]'
```

### Problema 5: isar_generator incompatível com bloc_test

**Causa:** `isar_generator ^3.1.0+1` depende de `analyzer >=4.6.0 <6.0.0`, que
conflita com `bloc_test ^9.1.7` + `flutter_test` do SDK atual.

**Situação atual:** O arquivo `modelo_calculo_isar.g.dart` foi escrito manualmente.
O Isar funciona, mas se o schema da coleção mudar, será necessário regenerar o
arquivo manualmente ou resolver o conflito de versões.

**Quando resolver:** Atualizar `bloc_test` para ^10.0.0 (requer flutter_bloc ^9.x)
ou aguardar o Isar 4.x que usa um generator diferente.

### Problema 6: WinAppDriver toma a porta 4723

**Causa:** Se o WinAppDriver for iniciado diretamente (não pelo Appium), ele sobe
na porta 4723 e o Appium não consegue subir na mesma porta.

**Solução:** Matar todos os processos relacionados antes de iniciar o Appium:
```powershell
Stop-Process -Name WinAppDriver -Force -ErrorAction SilentlyContinue
Stop-Process -Name node -Force -ErrorAction SilentlyContinue
# Depois iniciar: appium --log-level warn
```

### Problema 7: PowerShell bloqueado após reboot

**Causa:** Política de execução do PowerShell pode bloquear scripts `.ps1` após reboot.

**Solução:** Sempre usar `-ExecutionPolicy Bypass` ao chamar PowerShell:
```python
subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command", ...])
```

Ou iniciar o Appium via `cmd.exe /c appium.cmd` em vez de `.ps1`.

### Problema 8: sqlite3.dll ausente no Release

**Causa:** O Flutter no Windows não inclui automaticamente `sqlite3.dll` na pasta Release
quando usa `sqflite_common_ffi`.

**Sintoma:** App abre mas crasha ao tentar usar o banco SQLite.

**Solução temporária:** Copiar `sqlite3.dll` de outro projeto ou do sistema para a pasta
`build\windows\x64\runner\Release\`.

**Solução permanente:** Verificar se o `sqflite_common_ffi` inclui uma forma de
empacotar a DLL automaticamente no build Windows, ou usar um script de pós-build.

### Problema 9: native_assets/windows ausente após deletar build

**Causa:** Ao deletar a pasta `build\` manualmente, o arquivo `cmake_install.cmake`
referencia `native_assets/windows` que não existe mais.

**Solução:** Criar a pasta manualmente antes de buildar:
```powershell
New-Item -Path 'build\windows\x64\runner\Release\native_assets\windows' -ItemType Directory -Force
```

Ou simplesmente rodar `flutter build windows --release` — ele recria tudo.

### Problema 10: $pid é variável reservada no PowerShell

**Causa:** `$pid` é uma variável automática do PowerShell (Process ID atual).
Tentar atribuir `$pid = $proc.Id` gera erro "VariableNotWritable".

**Solução:** Usar outro nome de variável, como `$procId` ou `$appPid`.

---

## 6. Estrutura dos Testes

```
appium_testes/
├── conftest.py                    # Driver Appium — lançamento, HWND, fixture
├── iniciar_appium.bat             # Script para iniciar o Appium
├── pytest.ini                     # Configuração do pytest
├── paginas/                       # Page Object Model
│   ├── pagina_calculadora.py      # Interação com tela principal
│   ├── pagina_historico.py        # Interação com tela de histórico
│   └── pagina_configuracoes.py    # Interação com tela de configurações
└── testes/
    ├── teste_operacoes_basicas.py  # Soma, subtração, multiplicação, divisão
    ├── teste_desfazer_refazer.py   # Undo/redo (padrão Command)
    ├── teste_historico.py          # Histórico em tempo real (padrão Observer)
    └── teste_troca_banco.py        # Troca Isar ↔ SQLite em runtime
```

**Total: 19 testes E2E**

### Locators por tela

**Calculadora (Semantics label → Name no WinAppDriver):**
- Visor: `contains(@Name, "visor_calculadora")`
- Botões numéricos: `contains(@Name, "botao_0")` ... `contains(@Name, "botao_9")`
- Operadores: `contains(@Name, "botao_soma")`, `botao_subtracao`, `botao_multiplicacao`, `botao_divisao`
- Funções: `contains(@Name, "botao_limpar")`, `botao_apagar`, `botao_igual`
- Undo/Redo: `contains(@Name, "botao_desfazer")`, `contains(@Name, "botao_refazer")`
- Navegação: `By.NAME, "Histórico"` e `By.NAME, "Configurações"` (Name exato)

**Histórico:**
- Itens: `//*[@LocalizedControlType="text" and contains(@Name, "=")]`
- Botão limpar: `By.NAME, "Limpar histórico"`
- Botão voltar: `By.NAME, "Back"`

**Configurações:**
- Seleção de banco: `contains(@Name, "banco_isar")` / `contains(@Name, "banco_sqlite")`
- Toggle log: `contains(@Name, "toggle_log")`

---

## 7. Checklist de Recuperação Pós-Formatação

Após formatar o computador, seguir esta ordem:

### Fase 1 — Sistema
- [ ] Habilitar Developer Mode: Configurações → Sistema → Para Desenvolvedores

### Fase 2 — Flutter
- [ ] Instalar Flutter SDK (mesma versão: 3.41.6 ou superior)
- [ ] Adicionar `flutter\bin` ao PATH
- [ ] Verificar: `flutter doctor`

### Fase 3 — Node.js e Appium
- [ ] Instalar Node.js LTS
- [ ] `npm install -g appium`
- [ ] `appium driver install windows`

### Fase 4 — WinAppDriver
- [ ] Baixar WinAppDriver 1.2.1 do GitHub (microsoft/WinAppDriver/releases)
- [ ] Instalar (setup .msi)
- [ ] Definir variável de ambiente `APPIUM_WAD_PATH`:
  ```
  C:\Program Files (x86)\Windows Application Driver\WinAppDriver.exe
  ```

### Fase 5 — Python
- [ ] Instalar Python 3.12 (marcar "Add to PATH")
- [ ] `pip install Appium-Python-Client pytest pytest-html pytest-metadata`

### Fase 6 — Projeto
- [ ] Clonar/copiar o projeto para `C:\Users\{user}\Documents\Projetos\IA_Calculadora`
- [ ] `cd calculadora && flutter pub get`
- [ ] `flutter build windows --release`
- [ ] Verificar que `sqlite3.dll` está na pasta Release (copiar se necessário)

### Fase 7 — Validação
- [ ] Abrir terminal 1: executar `iniciar_appium.bat`
- [ ] Abrir terminal 2: `python -m pytest testes/ -v`
- [ ] Esperado: **19/19 testes passando**

### Comandos de Diagnóstico Rápido

```powershell
# Verificar versões
node --version          # deve ser 20+
appium --version        # deve ser 3.x
appium driver list --installed  # deve mostrar windows@5.x.x
python --version        # deve ser 3.12

# Verificar se WinAppDriver existe
Test-Path "C:\Program Files (x86)\Windows Application Driver\WinAppDriver.exe"

# Verificar Developer Mode
Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" -Name AllowDevelopmentWithoutDevLicense

# Testar se Appium sobe corretamente
$env:APPIUM_WAD_PATH = "C:\Program Files (x86)\Windows Application Driver\WinAppDriver.exe"
appium --log-level debug
# Deve mostrar: Appium REST http interface listener started on 0.0.0.0:4723
```

---

## Notas Finais

- Os testes levam ~5-6 minutos para rodar todos os 19 porque cada teste reinicia
  o app (4s de boot + 3s de UIA) — total ~7s por teste só de setup.
- O Appium deve estar rodando **antes** de rodar o pytest.
- Se um teste travar ou o app não fechar, usar:
  ```powershell
  Stop-Process -Name calculadora -Force -ErrorAction SilentlyContinue
  ```
- Os bancos de dados ficam em `C:\Users\{user}\Documents\calculadora_app\db\`
- Para limpar o estado dos bancos (útil em debugging): deletar os arquivos nessa pasta.
