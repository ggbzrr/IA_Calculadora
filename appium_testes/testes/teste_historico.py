"""
Testes E2E do Histórico de Cálculos (Padrão Observer).

OBJETIVO:
Verificar que:
1. O histórico é atualizado em tempo real após cada cálculo
2. A tela de histórico mostra os cálculos corretos
3. Limpar o histórico remove todos os itens
"""

import time


class TestHistorico:
    """Testa a funcionalidade do histórico de cálculos."""

    def test_historico_atualiza_apos_calculo(self, calculadora, driver):
        """
        Realiza um cálculo e verifica que o histórico é atualizado.
        TESTA: Padrão Observer — a tela de histórico reage automaticamente.
        """
        from paginas.pagina_historico import PaginaHistorico

        # Realiza um cálculo
        calculadora.calcular(5, '+', 3)

        # Abre o histórico
        calculadora.abrir_historico()
        historico = PaginaHistorico(driver)
        time.sleep(0.5)

        # Deve ter pelo menos 1 item
        quantidade = historico.quantidade_calculos()
        assert quantidade >= 1, \
            f"Esperado pelo menos 1 cálculo no histórico, encontrou {quantidade}"

    def test_limpar_historico(self, calculadora, driver):
        """
        Realiza um cálculo, vai ao histórico, limpa e verifica que está vazio.
        """
        from paginas.pagina_historico import PaginaHistorico

        # Garante que há pelo menos 1 cálculo
        calculadora.calcular(2, '+', 2)
        calculadora.abrir_historico()

        historico = PaginaHistorico(driver)
        time.sleep(0.5)

        # Limpa o histórico
        historico.limpar_historico()
        time.sleep(0.5)

        # Agora deve estar vazio
        quantidade = historico.quantidade_calculos()
        assert quantidade == 0, \
            f"Esperado 0 cálculos após limpar, encontrou {quantidade}"

    def test_historico_exibe_multiplos_calculos(self, calculadora, driver):
        """
        Realiza 3 cálculos e verifica que todos aparecem no histórico.
        """
        from paginas.pagina_historico import PaginaHistorico

        calculadora.calcular(1, '+', 1)  # = 2
        calculadora.calcular(2, '×', 3)  # = 6
        calculadora.calcular(10, '-', 4)  # = 6

        calculadora.abrir_historico()
        historico = PaginaHistorico(driver)
        time.sleep(0.5)

        quantidade = historico.quantidade_calculos()
        assert quantidade >= 3, \
            f"Esperado pelo menos 3 cálculos, encontrou {quantidade}"
