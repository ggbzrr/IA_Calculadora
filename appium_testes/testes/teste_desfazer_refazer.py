"""
Testes E2E do padrão Command — Desfazer (↩) e Refazer (↪).

OBJETIVO:
Verificar que as pilhas de undo/redo funcionam corretamente na UI real,
interagindo com o app como um usuário real faria.
"""


class TestDesfazerRefazer:
    """Testa o comportamento de undo/redo via interface do usuário."""

    def test_desfazer_ultimo_digito(self, calculadora):
        """
        Digita '53', desfaz uma vez → visor deve mostrar '5'.
        TESTA: ComandoDigitar.desfazer() remove o último caractere.
        """
        calculadora.tocar_numero(5)
        calculadora.tocar_numero(3)
        calculadora.tocar_desfazer()

        visor = calculadora.obter_texto_visor()
        assert visor == '5', f"Esperado '5', obtido '{visor}'"

    def test_refazer_apos_desfazer(self, calculadora):
        """
        Digita '53', desfaz → refaz → visor deve mostrar '53'.
        TESTA: Pilha de refazer restaura o estado desfeito.
        """
        calculadora.tocar_numero(5)
        calculadora.tocar_numero(3)
        calculadora.tocar_desfazer()
        calculadora.tocar_refazer()

        visor = calculadora.obter_texto_visor()
        assert visor == '53', f"Esperado '53', obtido '{visor}'"

    def test_desfazer_multiplas_vezes(self, calculadora):
        """
        Digita '123', desfaz 3 vezes → visor deve mostrar '0'.
        TESTA: Cada desfazer remove um dígito; ao esvaziar, fica '0'.
        """
        calculadora.tocar_numero(1)
        calculadora.tocar_numero(2)
        calculadora.tocar_numero(3)
        calculadora.tocar_desfazer()  # '12'
        calculadora.tocar_desfazer()  # '1'
        calculadora.tocar_desfazer()  # '0'

        visor = calculadora.obter_texto_visor()
        assert visor == '0', f"Esperado '0', obtido '{visor}'"

    def test_novo_comando_limpa_refazer(self, calculadora):
        """
        Digita '5', desfaz, digita '7' → refazer NÃO deve funcionar.
        TESTA: Executar um novo comando limpa a pilha de refazer.
        """
        calculadora.tocar_numero(5)
        calculadora.tocar_desfazer()  # visor = '0'
        calculadora.tocar_numero(7)   # visor = '7', pilha refazer limpa

        # Toca refazer — não deve mudar nada pois a pilha está vazia
        calculadora.tocar_refazer()

        visor = calculadora.obter_texto_visor()
        assert visor == '7', \
            f"Esperado '7' (refazer não deve ter efeito), obtido '{visor}'"

    def test_desfazer_limpar(self, calculadora):
        """
        Digita '9', limpa (C), desfaz → visor deve mostrar '9' novamente.
        TESTA: ComandoLimpar salva o estado anterior para desfazer.
        """
        calculadora.tocar_numero(9)
        calculadora.tocar_limpar()    # visor = '0'
        calculadora.tocar_desfazer()  # deve restaurar '9'

        visor = calculadora.obter_texto_visor()
        assert visor == '9', \
            f"Esperado '9' após desfazer limpeza, obtido '{visor}'"
