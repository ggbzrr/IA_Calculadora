"""Debug: testa soma passo a passo."""
import os, time
from appium import webdriver
from selenium.webdriver.common.options import ArgOptions
from appium.webdriver.common.appiumby import AppiumBy

EXE_PATH = os.path.abspath(r"..\calculadora\build\windows\x64\runner\Release\calculadora.exe")

opts = ArgOptions()
opts.set_capability("platformName", "Windows")
opts.set_capability("appium:automationName", "Windows")
opts.set_capability("appium:app", EXE_PATH)

d = webdriver.Remote("http://127.0.0.1:4723", options=opts)
d.implicitly_wait(5)

def get_visor():
    el = d.find_element(AppiumBy.XPATH, '//*[starts-with(@Name, "visor_calculadora")]')
    nome = el.get_attribute('Name')
    print(f"  Visor Name: {repr(nome)}")
    partes = nome.split('\n')
    return partes[-1].strip()

def click_label(label):
    el = d.find_element(AppiumBy.XPATH, f'//*[starts-with(@Name, "{label}")]')
    nome = el.get_attribute('Name')
    print(f"  Clicando: {repr(nome)}")
    el.click()
    time.sleep(0.2)

try:
    print("=== Estado inicial ===")
    print("Visor:", get_visor())

    print("\n=== Digitando 2 ===")
    click_label('botao_2')
    print("Visor:", get_visor())

    print("\n=== Clicando + ===")
    click_label('botao_soma')
    print("Visor:", get_visor())

    print("\n=== Digitando 3 ===")
    click_label('botao_3')
    print("Visor:", get_visor())

    print("\n=== Clicando = ===")
    click_label('botao_igual')
    time.sleep(0.5)
    print("Visor:", get_visor())

finally:
    d.quit()
