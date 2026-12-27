@echo off
chcp 65001 >nul
title Harmony - desfazer a traducao PT-BR
color 0E
setlocal

rem ============================================================
rem  Harmony: The Fall of Reverie - desfazer a traducao PT-BR
rem  Remove os 3 arquivos _P da pasta Paks e, se houver backup
rem  de uma traducao anterior (backup-traducao-ptbr), restaura
rem  o mais recente. Os arquivos originais do jogo nunca foram
rem  tocados, entao o jogo volta ao estado original da Steam.
rem  Codigos de saida: 0 ok, 1 nada removido.
rem ============================================================

set "APPID=1966420"
set "PASTA_JOGO=Harmony The Fall of Reverie"
set "JOGO="
set "STEAMAPPS="
set "MANIFEST="
set "CODIGO=1"

echo.
echo   ==============================================
echo     HARMONY - DESFAZER A TRADUCAO PT-BR
echo   ==============================================
echo.

rem --- detectar o jogo (mesma ordem do instalador) ---
if not "%~1"=="" call :testar_pasta_jogo "%~1"
if not defined JOGO if exist "%~dp0caminho-do-jogo.txt" for /f "usebackq delims=" %%L in ("%~dp0caminho-do-jogo.txt") do call :linha_caminho "%%L"
if not defined JOGO call :detectar_registro
if not defined JOGO for %%D in (C D E F G) do call :testar_comuns %%D

if not defined JOGO (
  echo   Nao encontrei o Harmony instalado pela Steam neste PC,
  echo   entao nao ha o que desfazer por aqui.
  echo.
  echo   Se o jogo estiver numa biblioteca fora do comum, arraste
  echo   a pasta do jogo para cima deste DESINSTALAR.bat, ou
  echo   escreva o caminho dela em caminho-do-jogo.txt.
  echo   Nada foi alterado.
  goto sair
)

set "PAKS=%JOGO%\HMY\Content\Paks"
echo   Jogo encontrado em:
echo   %JOGO%
echo.

rem --- ha traducao instalada ou backup para restaurar? ---
set "TEM_TRADUCAO=0"
for %%E in (pak ucas utoc) do if exist "%PAKS%\HMY-Windows_P.%%E" set "TEM_TRADUCAO=1"
call :achar_backup

if "%TEM_TRADUCAO%"=="0" if not defined RESTAURAR (
  echo   A traducao PT-BR nao esta instalada neste jogo.
  echo   Nada a fazer - o jogo ja esta como veio da Steam.
  set "CODIGO=0"
  goto sair
)

rem --- remover o trio atual ---
if "%TEM_TRADUCAO%"=="1" (
  echo   Removendo a traducao...
  for %%E in (pak ucas utoc) do if exist "%PAKS%\HMY-Windows_P.%%E" del /q "%PAKS%\HMY-Windows_P.%%E"
)
set "RESTOU=0"
for %%E in (pak ucas utoc) do if exist "%PAKS%\HMY-Windows_P.%%E" set "RESTOU=1"
if "%RESTOU%"=="1" (
  echo.
  echo   Nao consegui remover todos os arquivos da traducao.
  echo   Feche o jogo, se ele estiver aberto, e tente de novo.
  goto sair
)

rem --- restaurar o backup mais recente, se houver ---
if defined RESTAURAR (
  set "RESTAURADO_ECHO=1"
  echo   Restaurando a traducao anterior guardada em:
  echo   %JOGO%\backup-traducao-ptbr\%RESTAURAR%
  for %%E in (pak ucas utoc) do if exist "%JOGO%\backup-traducao-ptbr\%RESTAURAR%\HMY-Windows_P.%%E" move /y "%JOGO%\backup-traducao-ptbr\%RESTAURAR%\HMY-Windows_P.%%E" "%PAKS%\" >nul
  rmdir "%JOGO%\backup-traducao-ptbr\%RESTAURAR%" 2>nul
  call :achar_backup
)

echo.
echo   ==============================================
echo     PRONTO! Traducao removida.
echo.
if defined RESTAURADO_ECHO echo     A traducao anterior foi restaurada no lugar.
echo     O jogo esta como veio da Steam: Deutsch volta
echo     a ser alemao, e o English segue intacto.
if defined RESTAURAR echo.
if defined RESTAURAR echo     Ainda ha backup antigo guardado em
if defined RESTAURAR echo     %JOGO%\backup-traducao-ptbr
if defined RESTAURAR echo     Rodar este DESINSTALAR de novo restaura o
if defined RESTAURAR echo     proximo; apagar a pasta apaga os backups.
echo   ==============================================
echo.
set "CODIGO=0"
goto sair

:sair
if not defined HARMONY_SEM_PAUSA pause
exit /b %CODIGO%

rem ============================================================
rem  Sub-rotinas
rem ============================================================

rem backup mais recente com trio dentro (nomes com data ordenam)
:achar_backup
set "RESTAURAR="
if not exist "%JOGO%\backup-traducao-ptbr" goto :eof
for /f "delims=" %%D in ('dir /b /ad /o-n "%JOGO%\backup-traducao-ptbr" 2^>nul') do call :conferir_backup "%%D"
goto :eof

:conferir_backup
if defined RESTAURAR goto :eof
set "TEM_BACKUP_TRIO=0"
for %%E in (pak ucas utoc) do if exist "%JOGO%\backup-traducao-ptbr\%~1\HMY-Windows_P.%%E" set "TEM_BACKUP_TRIO=1"
if "%TEM_BACKUP_TRIO%"=="1" set "RESTAURAR=%~1"
goto :eof

:linha_caminho
if defined JOGO goto :eof
set "LINHA=%~1"
if not defined LINHA goto :eof
set "PRIMEIRO=%LINHA:~0,1%"
if "%PRIMEIRO%"=="#" goto :eof
if "%PRIMEIRO%"==";" goto :eof
call :testar_pasta_jogo "%LINHA%"
goto :eof

:testar_pasta_jogo
if defined JOGO goto :eof
set "CAND=%~1"
if not defined CAND goto :eof
set "RESTO=%CAND:~3,1%"
if "%CAND:~-1%"=="\" if defined RESTO set "CAND=%CAND:~0,-1%"
if exist "%CAND%\HMY\Content\Paks" (
  set "JOGO=%CAND%"
  set "STEAMAPPS=%CAND%\..\.."
  set "MANIFEST=%CAND%\..\..\appmanifest_%APPID%.acf"
  goto :eof
)
if exist "%CAND%\steamapps\common\%PASTA_JOGO%\HMY\Content\Paks" call :testar_biblioteca "%CAND%"
if defined JOGO goto :eof
if exist "%CAND%\common\%PASTA_JOGO%\HMY\Content\Paks" call :testar_biblioteca "%CAND%\.."
if defined JOGO goto :eof
if exist "%CAND%\%PASTA_JOGO%\HMY\Content\Paks" (
  set "JOGO=%CAND%\%PASTA_JOGO%"
  set "STEAMAPPS=%CAND%\.."
  set "MANIFEST=%CAND%\..\appmanifest_%APPID%.acf"
)
goto :eof

:testar_biblioteca
if defined JOGO goto :eof
set "BIB=%~1"
if not defined BIB goto :eof
set "RESTO=%BIB:~3,1%"
if "%BIB:~-1%"=="\" if defined RESTO set "BIB=%BIB:~0,-1%"
if not exist "%BIB%\steamapps\appmanifest_%APPID%.acf" goto :eof
set "INST=%PASTA_JOGO%"
for /f "tokens=4 delims=""" %%P in ('findstr /i /c:"installdir" "%BIB%\steamapps\appmanifest_%APPID%.acf" 2^>nul') do set "INST=%%P"
if not exist "%BIB%\steamapps\common\%INST%\HMY\Content\Paks" goto :eof
set "JOGO=%BIB%\steamapps\common\%INST%"
set "STEAMAPPS=%BIB%\steamapps"
set "MANIFEST=%BIB%\steamapps\appmanifest_%APPID%.acf"
goto :eof

:detectar_registro
set "RAIZ="
for /f "tokens=2*" %%A in ('reg query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul') do if /i "%%A"=="REG_SZ" set "RAIZ=%%B"
if defined RAIZ call :testar_raiz_steam "%RAIZ%"
if defined JOGO goto :eof
set "RAIZ="
for /f "tokens=2*" %%A in ('reg query "HKLM\SOFTWARE\WOW6432Node\Valve\Steam" /v InstallPath 2^>nul') do if /i "%%A"=="REG_SZ" set "RAIZ=%%B"
if defined RAIZ call :testar_raiz_steam "%RAIZ%"
if defined JOGO goto :eof
set "RAIZ="
for /f "tokens=2*" %%A in ('reg query "HKLM\SOFTWARE\Valve\Steam" /v InstallPath 2^>nul') do if /i "%%A"=="REG_SZ" set "RAIZ=%%B"
if defined RAIZ call :testar_raiz_steam "%RAIZ%"
goto :eof

:testar_raiz_steam
set "RAIZSTEAM=%~1"
set "RAIZSTEAM=%RAIZSTEAM:/=\%"
call :testar_biblioteca "%RAIZSTEAM%"
if defined JOGO goto :eof
if not exist "%RAIZSTEAM%\steamapps\libraryfolders.vdf" goto :eof
for /f "tokens=4 delims=""" %%P in ('findstr /i /c:"path" "%RAIZSTEAM%\steamapps\libraryfolders.vdf" 2^>nul') do call :testar_biblioteca_vdf "%%P"
goto :eof

:testar_biblioteca_vdf
set "BIBVDF=%~1"
if defined BIBVDF set "BIBVDF=%BIBVDF:\\=\%"
call :testar_biblioteca "%BIBVDF%"
goto :eof

:testar_comuns
call :testar_biblioteca "%~1:\SteamLibrary"
call :testar_biblioteca "%~1:\Program Files (x86)\Steam"
call :testar_biblioteca "%~1:\Steam"
goto :eof
