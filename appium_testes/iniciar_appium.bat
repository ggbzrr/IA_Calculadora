@echo off
echo ========================================
echo  Iniciando Appium para testes E2E
echo ========================================
set APPIUM_WAD_PATH=C:\Program Files (x86)\Windows Application Driver\WinAppDriver.exe
echo APPIUM_WAD_PATH=%APPIUM_WAD_PATH%
echo.
echo Mantenha esta janela aberta enquanto roda os testes!
echo.
appium --log-level warn
pause
