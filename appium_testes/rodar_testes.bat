@echo off
echo ========================================
echo  Rodando testes E2E da Calculadora
echo ========================================
cd /d %~dp0
C:\Users\ggbzr\AppData\Local\Programs\Python\Python312\python.exe -m pytest testes/ -v --tb=short
pause
