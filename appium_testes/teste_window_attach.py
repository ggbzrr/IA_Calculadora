"""Testa conexão ao app já aberto via appTopLevelWindow."""
import os, sys, time, subprocess, re
from appium import webdriver
from selenium.webdriver.common.options import ArgOptions

sys.stdout.reconfigure(encoding='utf-8')
EXE_PATH = r"C:\Users\ggbzr\Documents\Projetos\IA_Calculadora\calculadora\build\windows\x64\runner\Release\calculadora.exe"

# 1. Inicia o app manualmente
proc = subprocess.Popen([EXE_PATH])
print(f"App iniciado com PID: {proc.pid}")
time.sleep(3)  # Aguarda a janela aparecer

# 2. Encontra o handle da janela via powershell
result = subprocess.run(
    ['powershell', '-Command',
     f'(Get-Process -Id {proc.pid}).MainWindowHandle'],
    capture_output=True, text=True
)
hwnd = result.stdout.strip()
print(f"Window Handle (HWND): {hwnd}")

if not hwnd or hwnd == '0':
    print("Janela não encontrada via MainWindowHandle. Tentando via titulo...")
    result2 = subprocess.run(
        ['powershell', '-Command',
         'Get-Process | Where-Object {$_.MainWindowTitle -ne ""} | Select-Object Id,MainWindowTitle,MainWindowHandle | Format-List'],
        capture_output=True, text=True
    )
    print(result2.stdout)
    proc.terminate()
    sys.exit(1)

hwnd_hex = hex(int(hwnd))
print(f"HWND hex: {hwnd_hex}")

# 3. Conecta ao app já aberto
opts = ArgOptions()
opts.set_capability("platformName", "Windows")
opts.set_capability("appium:automationName", "Windows")
opts.set_capability("appium:appTopLevelWindow", hwnd_hex)

try:
    d = webdriver.Remote("http://127.0.0.1:4723", options=opts)
    d.implicitly_wait(5)
    print("Conectado com sucesso!")
    source = d.page_source
    print(f"Page source length: {len(source)}")
    names = re.findall(r'Name="([^"]{1,50})"', source)
    for n in sorted(set(names))[:10]:
        if n.strip():
            print(f"  {ascii(n)}")
    d.quit()
finally:
    proc.terminate()
