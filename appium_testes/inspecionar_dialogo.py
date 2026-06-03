"""Inspeciona o diálogo de confirmação de limpeza do histórico."""
import os, sys, time, re
from appium import webdriver
from selenium.webdriver.common.options import ArgOptions
from appium.webdriver.common.appiumby import AppiumBy

sys.stdout.reconfigure(encoding='utf-8')
EXE_PATH = os.path.abspath(r"..\calculadora\build\windows\x64\runner\Release\calculadora.exe")

opts = ArgOptions()
opts.set_capability("platformName", "Windows")
opts.set_capability("appium:automationName", "Windows")
opts.set_capability("appium:app", EXE_PATH)

d = webdriver.Remote("http://127.0.0.1:4723", options=opts)
d.implicitly_wait(8)

def dump_all():
    source = d.page_source
    items = re.findall(r'<(\w+)[^>]*Name=\"([^\"]{1,200})\"', source)
    for tag, name in items:
        n = name.strip()
        if n and n not in ('FLUTTER_RUNNER_WIN32_WINDOW', 'FLUTTERVIEW', 'calculadora'):
            print(f'  {tag}: {ascii(n)}')

try:
    time.sleep(1)

    def click_prefix(label):
        el = d.find_element(AppiumBy.XPATH, f'//*[starts-with(@Name, "{label}")]')
        el.click()
        time.sleep(0.2)

    # Faz cálculo e vai para histórico
    click_prefix('botao_2'); click_prefix('botao_soma'); click_prefix('botao_3'); click_prefix('botao_igual')
    time.sleep(0.4)
    d.find_element(AppiumBy.NAME, 'Histórico').click()
    time.sleep(1.5)

    print("=== HISTÓRICO ===")
    dump_all()

    # Clica em Limpar histórico
    d.find_element(AppiumBy.NAME, 'Limpar histórico').click()
    time.sleep(0.8)

    print("\n=== APÓS CLICAR LIMPAR (diálogo?) ===")
    dump_all()

    with open('dialogo_source.xml', 'w', encoding='utf-8') as f:
        f.write(d.page_source)
    print("\n[Salvo em dialogo_source.xml]")

finally:
    d.quit()
