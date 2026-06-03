"""
Configuração do driver Appium para os testes E2E da Calculadora Flutter.

PLATAFORMA: Windows Desktop (app .exe)
DRIVER: appium-windows-driver (WinAppDriver via Appium 3.x)
CLIENTE: Appium-Python-Client 5.x + Selenium 4.x

PRÉ-REQUISITOS:
  1. Appium instalado: npm install -g appium
  2. Driver Windows instalado: appium driver install windows
  3. App compilado: flutter build windows
  4. Appium rodando com APPIUM_WAD_PATH:
     set APPIUM_WAD_PATH=C:\\Program Files (x86)\\Windows Application Driver\\WinAppDriver.exe
     appium

COMO RODAR:
  # Terminal 1 (PowerShell como Admin ou com Developer Mode habilitado):
  $env:APPIUM_WAD_PATH = "C:\\Program Files (x86)\\Windows Application Driver\\WinAppDriver.exe"
  appium

  # Terminal 2:
  cd appium_testes
  pytest testes/ -v
"""

import os
import re
import time
import subprocess
import pytest
from appium import webdriver
from selenium.webdriver.common.options import ArgOptions

# ─── Caminho do executável compilado ────────────────────────────────────────
EXE_PATH = os.path.abspath(
    r"..\calculadora\build\windows\x64\runner\Release\calculadora.exe"
)

# Endereço do servidor Appium
APPIUM_SERVER = "http://127.0.0.1:4723"

# Classe da janela Flutter no Windows
FLUTTER_WINDOW_CLASS = "FLUTTER_RUNNER_WIN32_WINDOW"


def _matar_calculadora():
    """Encerra todos os processos da calculadora via PowerShell."""
    subprocess.run(
        ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command",
         "Stop-Process -Name calculadora -Force -ErrorAction SilentlyContinue"],
        capture_output=True
    )
    time.sleep(2.0)




def _encontrar_hwnd(pid: int, timeout: float = 15.0) -> str:
    """
    Busca o HWND da janela Flutter pelo PID via PowerShell.

    O Flutter no Windows tem MainWindowHandle=0, então usamos EnumWindows
    para encontrar a janela pela classe FLUTTER_RUNNER_WIN32_WINDOW.
    Retorna o HWND em hexadecimal (ex: "0x1A2B3C").
    """
    script = f"""
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Text;
public class WinFind {{
    public delegate bool Proc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] public static extern bool EnumWindows(Proc e, IntPtr p);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
}}
'@
$targetPid = [uint32]{pid}
$result = $null
[WinFind]::EnumWindows([WinFind+Proc]{{
    param($h, $l)
    $p = [uint32]0
    [WinFind]::GetWindowThreadProcessId($h, [ref]$p) | Out-Null
    if ($p -eq $targetPid) {{
        $c = New-Object System.Text.StringBuilder 256
        [WinFind]::GetClassName($h, $c, 256) | Out-Null
        if ($c.ToString() -eq '{FLUTTER_WINDOW_CLASS}') {{
            $script:result = '0x' + $h.ToInt64().ToString('X')
        }}
    }}
    return $true
}}, [IntPtr]::Zero) | Out-Null
Write-Host $result
"""
    deadline = time.time() + timeout
    while time.time() < deadline:
        r = subprocess.run(
            ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command", script],
            capture_output=True, text=True
        )
        hwnd = r.stdout.strip()
        if hwnd and hwnd.startswith("0x") and hwnd != "0x0":
            return hwnd
        time.sleep(1.0)
    raise RuntimeError(f"Janela Flutter não encontrada para PID {pid} após {timeout}s")


def _aguardar_elementos_flutter(driver, timeout: float = 15.0):
    """
    Aguarda o Flutter expor elementos na árvore UIA.

    O Flutter no Windows só ativa o modo de acessibilidade após o WinAppDriver
    se conectar via UIA. Após a conexão, pode levar alguns segundos para a
    árvore de semântica ser populada com os widgets (botões, visor, etc.).

    Faz polling do page_source até encontrar um elemento filho além do
    FLUTTERVIEW vazio, ou até o timeout.
    """
    from selenium.webdriver.common.by import By
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            # Tenta encontrar qualquer botão da calculadora
            elementos = driver.find_elements(By.XPATH, '//*[@ClassName="Button"]')
            if elementos:
                return
            # Alternativa: verificar se page_source tem mais que FLUTTERVIEW
            src = driver.page_source
            if 'botao_' in src or ('Button' in src and 'FLUTTERVIEW' not in src.split('Button')[0].split('\n')[-1]):
                return
        except Exception:
            pass
        time.sleep(1.0)
    # Timeout — continua mesmo assim (os testes darão erro mais claro)


# ─── Fixture principal ───────────────────────────────────────────────────────

@pytest.fixture(scope="function")
def driver():
    """
    Inicia a calculadora manualmente, localiza o HWND da janela Flutter via
    EnumWindows e conecta ao WinAppDriver usando appTopLevelWindow.

    Esta abordagem contorna o bug do WinAppDriver que não consegue localizar
    janelas Flutter quando MainWindowHandle=0.
    """
    _matar_calculadora()

    # Lança o app manualmente
    proc = subprocess.Popen([EXE_PATH])
    time.sleep(4.0)  # Aguarda Flutter renderizar a janela

    # Encontra o HWND via EnumWindows
    hwnd = _encontrar_hwnd(proc.pid)

    # Conecta ao app já aberto via HWND
    opts = ArgOptions()
    opts.set_capability("platformName", "Windows")
    opts.set_capability("appium:automationName", "Windows")
    opts.set_capability("appium:appTopLevelWindow", hwnd)

    d = webdriver.Remote(APPIUM_SERVER, options=opts)
    d.implicitly_wait(10)

    # Aguarda o Flutter expor a árvore de semântica UIA.
    # O Flutter só ativa o modo de acessibilidade após receber o primeiro
    # evento UIA (que o WinAppDriver envia ao se conectar). Pode levar até
    # ~5s para a árvore estar populada.
    _aguardar_elementos_flutter(d)

    yield d

    try:
        d.quit()
    except Exception:
        pass
    _matar_calculadora()


@pytest.fixture(scope="function")
def calculadora(driver):
    from paginas.pagina_calculadora import PaginaCalculadora
    return PaginaCalculadora(driver)


@pytest.fixture(scope="function")
def historico(driver):
    from paginas.pagina_historico import PaginaHistorico
    return PaginaHistorico(driver)


@pytest.fixture(scope="function")
def configuracoes(driver):
    from paginas.pagina_configuracoes import PaginaConfiguracoes
    return PaginaConfiguracoes(driver)
