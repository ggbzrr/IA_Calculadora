"""
Page Object Model — Tela de Configurações (Windows Desktop).

PADRÃO APLICADO: Page Object Model (POM)

Locators descobertos via inspeção do page source do WinAppDriver.
- Bancos aparecem como Text com Name iniciando com "Isar Database" ou "SQLite"
- Log aparece como CheckBox com Name iniciando com "Log de operações"
"""

import time
from appium.webdriver.common.appiumby import AppiumBy


class PaginaConfiguracoes:
    """Abstrai a interação com a tela de configurações."""

    PREFIX_ISAR = "Isar Database"
    PREFIX_SQLITE = "SQLite"
    PREFIX_LOG = "Log de opera"

    def __init__(self, driver):
        self.driver = driver

    def selecionar_banco_isar(self):
        """Seleciona o banco Isar Database."""
        self.driver.find_element(
            AppiumBy.XPATH,
            f'//*[contains(@Name, "{self.PREFIX_ISAR}")]'
        ).click()
        time.sleep(1.5)  # Aguarda troca do banco

    def selecionar_banco_sqlite(self):
        """Seleciona o banco SQLite."""
        self.driver.find_element(
            AppiumBy.XPATH,
            f'//*[contains(@Name, "{self.PREFIX_SQLITE}")]'
        ).click()
        time.sleep(1.5)  # Aguarda troca do banco

    def banco_isar_visivel(self) -> bool:
        """Verifica se o card do Isar está visível."""
        try:
            self.driver.find_element(
                AppiumBy.XPATH,
                f'//*[contains(@Name, "{self.PREFIX_ISAR}")]'
            )
            return True
        except Exception:
            return False

    def banco_sqlite_visivel(self) -> bool:
        """Verifica se o card do SQLite está visível."""
        try:
            self.driver.find_element(
                AppiumBy.XPATH,
                f'//*[contains(@Name, "{self.PREFIX_SQLITE}")]'
            )
            return True
        except Exception:
            return False

    def alternar_log(self):
        """Liga ou desliga o log de operações (CheckBox)."""
        self.driver.find_element(
            AppiumBy.XPATH,
            f'//*[contains(@Name, "{self.PREFIX_LOG}")]'
        ).click()
        time.sleep(0.3)

    def voltar(self):
        """Volta para a tela anterior."""
        self.driver.find_element(AppiumBy.NAME, 'Back').click()
        time.sleep(0.3)
