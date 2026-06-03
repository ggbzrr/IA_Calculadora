"""Inspeciona a UI das telas de histórico e configurações."""
import os, sys, time, re
from appium import webdriver
from selenium.webdriver.common.options import ArgOptions
from appium.webdriver.common.appiumby import AppiumBy

# Força UTF-8 na saída
sys.stdout.reconfigure(encoding='utf-8')

EXE_PATH = os.path.abspath(r"..\calculadora\build\windows\x64\runner\Release\calculadora.exe")

opts = ArgOptions()
opts.set_capability("platformName", "Windows")
opts.set_capability("appium:automationName", "Windows")
opts.set_capability("appium:app", EXE_PATH)

d = webdriver.Remote("http://127.0.0.1:4723", options=opts)
d.implicitly_wait(5)

def dump_names(titulo):
    print(f"\n=== {titulo} ===")
    source = d.page_source
    names = re.findall(r'Name="([^"]{1,80})"', source)
    for n in sorted(set(names)):
        stripped = n.strip()
        if stripped and stripped not in ('FLUTTER_RUNNER_WIN32_WINDOW', 'FLUTTERVIEW'):
            print(f"  {ascii(n)}")

try:
    # Faz um cálculo primeiro
    def click_prefix(label):
        el = d.find_element(AppiumBy.XPATH, f'//*[starts-with(@Name, "{label}")]')
        el.click()
        time.sleep(0.15)

    def click_name(name):
        el = d.find_element(AppiumBy.NAME, name)
        el.click()
        time.sleep(0.2)

    click_prefix('botao_limpar')
    click_prefix('botao_2'); click_prefix('botao_soma'); click_prefix('botao_3'); click_prefix('botao_igual')
    time.sleep(0.5)

    # Abre histórico
    click_name('Histórico')
    time.sleep(1.5)
    dump_names("TELA HISTÓRICO")

    # Salva o XML
    with open('historico_source.xml', 'w', encoding='utf-8') as f:
        f.write(d.page_source)

    # Tenta voltar - procura botão de volta
    back_els = d.find_elements(AppiumBy.XPATH, '//*[contains(@Name, "oltar") or contains(@Name, "ack") or contains(@Name, "←")]')
    print(f"\nBotões 'voltar': {[e.get_attribute('Name') for e in back_els]}")

    if back_els:
        back_els[0].click()
        time.sleep(0.5)

    # Abre configurações
    click_name('Configurações')
    time.sleep(1.5)
    dump_names("TELA CONFIGURAÇÕES")

    with open('config_source.xml', 'w', encoding='utf-8') as f:
        f.write(d.page_source)

finally:
    d.quit()
