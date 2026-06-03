"""
Testes E2E das operações básicas da calculadora.

PADRÃO: Page Object Model
Cada teste usa a `calculadora` fixture para realizar operações de alto nível,
sem se preocupar com os detalhes de como tocar cada botão.
"""

import pytest


class TestOperacoesBasicas:
    """Testa as quatro operações matemáticas fundamentais."""

    def test_soma_simples(self, calculadora):
        """2 + 3 deve resultar em 5."""
        resultado = calculadora.calcular(2, '+', 3)
        assert resultado == '5', f"Esperado '5', obtido '{resultado}'"

    def test_subtracao_simples(self, calculadora):
        """10 - 4 deve resultar em 6."""
        resultado = calculadora.calcular(10, '-', 4)
        assert resultado == '6', f"Esperado '6', obtido '{resultado}'"

    def test_multiplicacao_simples(self, calculadora):
        """3 × 7 deve resultar em 21."""
        resultado = calculadora.calcular(3, '×', 7)
        assert resultado == '21', f"Esperado '21', obtido '{resultado}'"

    def test_divisao_simples(self, calculadora):
        """8 ÷ 2 deve resultar em 4."""
        resultado = calculadora.calcular(8, '÷', 2)
        assert resultado == '4', f"Esperado '4', obtido '{resultado}'"

    def test_divisao_por_zero_exibe_erro(self, calculadora):
        """10 ÷ 0 deve exibir mensagem de erro (não travar o app)."""
        calculadora.tocar_numero(10)
        calculadora.tocar_operador('÷')
        calculadora.tocar_numero(0)
        calculadora.tocar_igual()

        visor = calculadora.obter_texto_visor()
        # O visor deve mostrar alguma mensagem de erro
        assert 'Erro' in visor or 'erro' in visor, \
            f"Esperado mensagem de erro, obtido '{visor}'"

    def test_visor_inicial_exibe_zero(self, calculadora):
        """O visor deve iniciar com '0'."""
        visor = calculadora.obter_texto_visor()
        assert visor == '0', f"Esperado '0', obtido '{visor}'"

    def test_limpar_reseta_visor(self, calculadora):
        """Após tocar C, o visor deve voltar a '0'."""
        calculadora.tocar_numero(123)
        calculadora.tocar_limpar()
        visor = calculadora.obter_texto_visor()
        assert visor == '0', f"Esperado '0' após limpar, obtido '{visor}'"

    def test_sequencia_operacoes(self, calculadora):
        """
        Testa uma sequência: calcula 5+3=8, depois 8×2=16.
        Verifica que o resultado de uma operação pode ser usado na próxima.
        """
        calculadora.calcular(5, '+', 3)  # = 8
        calculadora.tocar_operador('×')
        calculadora.tocar_numero(2)
        calculadora.tocar_igual()

        resultado = calculadora.obter_texto_visor()
        assert resultado == '16', f"Esperado '16', obtido '{resultado}'"
