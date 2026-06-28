@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

set "REPO_NAME=%~1"
if "%REPO_NAME%"=="" set "REPO_NAME=dozunda"

set "VISIBILITY=%~2"
if "%VISIBILITY%"=="" set "VISIBILITY=public"

echo.
echo Dozunda GitHub yayinlama islemi baslatiliyor...
echo Hedef: https://github.com/itsmertdemirr/%REPO_NAME%
echo.

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\publish-github.ps1" -Owner "itsmertdemirr" -RepositoryName "%REPO_NAME%" -Visibility "%VISIBILITY%"
set "EXIT_CODE=%ERRORLEVEL%"

echo.
if not "%EXIT_CODE%"=="0" (
    echo Yayinlama tamamlanamadi. Yukaridaki hata mesajini kontrol edin.
) else (
    echo Proje GitHub'a yuklendi ve tarayicida acildi.
)
echo.
pause
exit /b %EXIT_CODE%
