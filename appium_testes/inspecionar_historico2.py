"""Inspeciona histórico após cálculo na mesma sessão."""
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
d.implicitly_wait(10)  # espera mais tempo

def dump_all_names(label=''):
    print(f"\n=== {label} ===")
    source = d.page_source
    items = re.findall(r'<(\w+)[^>]*Name=\"([^\"]{1,200})\"', source)
    for tag, name in items:
        if name.strip() and name not in ('FLUTTER_RUNNER_WIN32_WINDOW', 'FLUTTERVIEW', 'calculadora'):
            print(f'  {tag}: {ascii(name)}')

try:
    time.sleep(2)  # aguarda app inicializar
    dump_all_names("ESTADO INICIAL")

    def click_prefix(label):
        el = d.find_element(AppiumBy.XPATH, f'//*[starts-with(@Name, "{label}")]')
        el.click()
        time.sleep(0.2)

    # Faz 2 cálculos
    click_prefix('botao_limpar')
    click_prefix('botao_2'); click_prefix('botao_soma'); click_prefix('botao_3'); click_prefix('botao_igual')
    time.sleep(0.5)
    click_prefix('botao_limpar')
    click_prefix('botao_1'); click_prefix('botao_multiplicacao'); click_prefix('botao_5'); click_prefix('botao_igual')
    time.sleep(0.5)

    # Abre histórico
    d.find_element(AppiumBy.NAME, 'Histórico').click()
    time.sleep(2)

    dump_all_names("TELA HISTÓRICO (após cálculos)")

    with open('historico2_source.xml', 'w', encoding='utf-8') as f:
        f.write(d.page_source)
    print("\n[Salvo em historico2_source.xml]")

finally:
    d.quit()
