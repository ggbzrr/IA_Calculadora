"""
Page Object Model — Tela da Calculadora (Windows Desktop).

PADRÃO APLICADO: Page Object Model (POM)
Os elementos são localizados via Name, que o Flutter Windows expõe
através do Semantics(label: '...').

OBSERVAÇÃO: O WinAppDriver expõe o Name como:
  "botao_soma\n+" para botões (label + value)
  "visor_calculadora\n0" para o visor (label + value)
A busca por NAME faz match parcial no início da string.
"""

import time
from appium.webdriver.common.appiumby import AppiumBy


# Mapa de dígito/símbolo → AutomationId do botão (label Semantics)
_LABEL_BOTAO = {
    '0': 'botao_0',
    '1': 'botao_1',
    '2': 'botao_2',
    '3': 'botao_3',
    '4': 'botao_4',
    '5': 'botao_5',
    '6': 'botao_6',
    '7': 'botao_7',
    '8': 'botao_8',
    '9': 'botao_9',
    '.': 'botao_.',
    '+': 'botao_soma',
    '-': 'botao_subtracao',
    '×': 'botao_multiplicacao',
    '÷': 'botao_divisao',
    '=': 'botao_igual',
    'C': 'botao_limpar',
    '⌫': 'botao_apagar',
    '↩': 'botao_desfazer',
    '↪': 'botao_refazer',
    # Navegação
    'Histórico': 'Histórico',
    'Configurações': 'Configurações',
}


class PaginaCalculadora:
    """Abstrai a interação com a tela principal da calculadora."""

    LABEL_VISOR = 'visor_calculadora'

    def __init__(self, driver):
        self.driver = driver

    # ─── Ações de navegação ─────────────────────────────────────────────

    def abrir_historico(self):
        self._tocar_por_nome('Histórico')

    def abrir_configuracoes(self):
        self._tocar_por_nome('Configurações')

    # ─── Ações da calculadora ───────────────────────────────────────────

    def tocar_numero(self, numero):
        for digito in str(numero):
            label = _LABEL_BOTAO.get(digito, f'botao_{digito}')
            self._tocar_por_label_prefixo(label)

    def tocar_operador(self, operador: str):
        label = _LABEL_BOTAO.get(operador, f'botao_{operador}')
        self._tocar_por_label_prefixo(label)

    def tocar_igual(self):
        self._tocar_por_label_prefixo('botao_igual')

    def tocar_limpar(self):
        self._tocar_por_label_prefixo('botao_limpar')

    def tocar_apagar(self):
        self._tocar_por_label_prefixo('botao_apagar')

    def tocar_desfazer(self):
        self._tocar_por_label_prefixo('botao_desfazer')

    def tocar_refazer(self):
        self._tocar_por_label_prefixo('botao_refazer')

    # ─── Consultas ──────────────────────────────────────────────────────

    def obter_texto_visor(self) -> str:
        """Retorna o texto do visor buscando pelo Name (contém o label)."""
        elemento = self.driver.find_element(
            AppiumBy.XPATH,
            f'//*[contains(@Name, "{self.LABEL_VISOR}")]'
        )
        # O Name é "visor_calculadora\n<expressão>\n<valor>" ou "visor_calculadora\n<valor>"
        # Retorna o último segmento (o valor atual do visor)
        nome = elemento.get_attribute('Name')
        partes = nome.split('\n')
        return partes[-1].strip()

    # ─── Operação composta ──────────────────────────────────────────────

    def calcular(self, a, operador: str, b) -> str:
        self.tocar_limpar()
        self.tocar_numero(a)
        self.tocar_operador(operador)
        self.tocar_numero(b)
        self.tocar_igual()
        time.sleep(0.3)
        return self.obter_texto_visor()

    # ─── Auxiliar interno ───────────────────────────────────────────────

    def _tocar_por_label_prefixo(self, label: str):
        """Encontra elemento cujo Name contém o label e clica.

        O WinAppDriver não suporta starts-with() em XPath.
        Usamos contains() que é suportado.
        O Name dos elementos Flutter é 'label\nrotulo', então contains funciona.
        """
        elemento = self.driver.find_element(
            AppiumBy.XPATH,
            f'//*[contains(@Name, "{label}")]'
        )
        elemento.click()
        time.sleep(0.1)

    def _tocar_por_nome(self, nome: str):
        """Clica em elemento com Name exato (para botões de navegação)."""
        elemento = self.driver.find_element(AppiumBy.NAME, nome)
        elemento.click()
        time.sleep(0.1)
