"""Script temporário para inspecionar a árvore de UI do app."""
import os
from appium import webdriver
from selenium.webdriver.common.options import ArgOptions

EXE_PATH = os.path.abspath(
    r"..\calculadora\build\windows\x64\runner\Release\calculadora.exe"
)

opts = ArgOptions()
opts.set_capability("platformName", "Windows")
opts.set_capability("appium:automationName", "Windows")
opts.set_capability("appium:app", EXE_PATH)

print(f"Conectando ao app: {EXE_PATH}")
d = webdriver.Remote("http://127.0.0.1:4723", options=opts)
d.implicitly_wait(5)

try:
    print("\n=== PAGE SOURCE (primeiros 5000 chars) ===")
    source = d.page_source
    print(source[:5000])

    with open("page_source.xml", "w", encoding="utf-8") as f:
        f.write(source)
    print("\n[Salvo em page_source.xml]")
finally:
    d.quit()
