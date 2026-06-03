"""
Page Object Model — Tela do Histórico (Windows Desktop).

PADRÃO APLICADO: Page Object Model (POM)

Locators descobertos via inspeção do page source do WinAppDriver.
Os itens do histórico aparecem como Text com Name no formato:
  "2 + 3 = 5\n21/04/2026 07:36\n+"
"""

import time
from appium.webdriver.common.appiumby import AppiumBy


class PaginaHistorico:
    """Abstrai a interação com a tela de histórico de cálculos."""

    BOTAO_LIMPAR = "Limpar histórico"
    BOTAO_VOLTAR = "Back"
    INDICADOR_TEMPO_REAL = "Atualização em tempo real"

    def __init__(self, driver):
        self.driver = driver

    def esta_visivel(self) -> bool:
        """Verifica se o indicador de tempo real está visível."""
        try:
            self.driver.find_element(AppiumBy.NAME, self.INDICADOR_TEMPO_REAL)
            return True
        except Exception:
            return False

    def obter_calculos(self) -> list[str]:
        """
        Retorna a lista de expressões dos cálculos no histórico.
        Os itens são Text com Name contendo a expressão, ex: "2 + 3 = 5\n...".
        """
        # Busca todos os Text cujo Name contém "=" (padrão de expressão)
        itens = self.driver.find_elements(
            AppiumBy.XPATH,
            '//*[@LocalizedControlType="text" and contains(@Name, "=")]'
        )
        resultado = []
        for item in itens:
            nome = item.get_attribute('Name')
            # Pula o "Atualização em tempo real" e outros textos do UI
            if '=' in nome and '\n' in nome:
                # Pega apenas a expressão (primeira linha)
                expressao = nome.split('\n')[0]
                resultado.append(expressao)
        return resultado

    def quantidade_calculos(self) -> int:
        """Retorna quantos cálculos estão no histórico."""
        return len(self.obter_calculos())

    def limpar_historico(self):
        """Toca no botão de lixeira e confirma a limpeza."""
        # Aguarda a tela de histórico carregar completamente antes de clicar
        deadline = time.time() + 10
        while time.time() < deadline:
            try:
                self.driver.find_element(AppiumBy.NAME, self.BOTAO_LIMPAR).click()
                break
            except Exception:
                time.sleep(0.5)
        time.sleep(0.5)
        # Confirma no diálogo — botão "Limpar" (Name exato, é Button)
        self.driver.find_element(AppiumBy.NAME, 'Limpar').click()
        time.sleep(0.5)

    def voltar(self):
        """Volta para a tela da calculadora."""
        self.driver.find_element(AppiumBy.NAME, self.BOTAO_VOLTAR).click()
        time.sleep(0.3)
