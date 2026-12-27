@echo off
chcp 65001 >nul
title Harmony em portugues - instalador da traducao PT-BR
color 0E
setlocal

rem ============================================================
rem  Harmony: The Fall of Reverie - traducao PT-BR (nao oficial)
rem  Instalador de um clique. A traducao mora no idioma Deutsch
rem  do jogo; o English fica intacto. Nada do jogo original e
rem  apagado ou sobrescrito: so entram 3 arquivos novos (_P)
rem  na pasta HMY\Content\Paks, ao lado dos originais.
rem  Codigos de saida: 0 ok, 1 nao instalado, 2 pacote incompleto.
rem ============================================================

set "APPID=1966420"
set "PASTA_JOGO=Harmony The Fall of Reverie"
set "ORIGEM=%~dp0traducao"
set "JOGO="
set "STEAMAPPS="
set "MANIFEST="
set "CODIGO=1"

echo.
echo   ==============================================
echo     HARMONY: THE FALL OF REVERIE EM PORTUGUES
echo     traducao PT-BR nao oficial, feita com carinho
echo   ==============================================
echo.

rem --- 0) o trio da traducao precisa estar ao lado do instalador ---
set "TRIO_OK=1"
for %%E in (pak ucas utoc) do call :conferir_trio %%E
if "%TRIO_OK%"=="0" (
  echo   O pacote esta incompleto: nao encontrei os 3 arquivos
  echo   HMY-Windows_P.pak / .ucas / .utoc na pasta traducao\
  echo   ao lado deste instalador.
  echo.
  echo   Baixe o pacote completo de novo e tente outra vez.
  echo   Nada foi alterado.
  set "CODIGO=2"
  goto sair
)

rem --- 1) detectar o jogo ---
rem ordem: pasta arrastada para cima do .bat, caminho-do-jogo.txt,
rem registro da Steam + libraryfolders.vdf, pastas comuns.
if not "%~1"=="" call :testar_pasta_jogo "%~1"
if not defined JOGO if exist "%~dp0caminho-do-jogo.txt" for /f "usebackq delims=" %%L in ("%~dp0caminho-do-jogo.txt") do call :linha_caminho "%%L"
if not defined JOGO call :detectar_registro
if not defined JOGO for %%D in (C D E F G) do call :testar_comuns %%D

if not defined JOGO (
  echo   Nao encontrei o Harmony instalado pela Steam neste PC.
  echo.
  echo   Confira se o jogo esta instalado na Steam e tente de novo.
  echo   Se ele estiver numa biblioteca fora do comum, voce pode:
  echo     - arrastar a pasta do jogo para cima deste instalador, ou
  echo     - escrever o caminho da pasta do jogo no arquivo
  echo       caminho-do-jogo.txt, ao lado deste instalador.
  echo     Na Steam: botao direito no jogo, Gerenciar,
  echo     Explorar arquivos locais - e essa a pasta.
  echo.
  echo   Nada foi alterado.
  goto sair
)

echo   Jogo encontrado em:
echo   %JOGO%
echo.

rem --- 2) validar a instalacao Steam original ---
call :validar_instalacao
if "%VALIDO%"=="0" (
  echo   Esta traducao foi feita para a copia original do Harmony
  echo   na Steam, e nao consegui confirmar essa instalacao aqui:
  if "%FALTA_MANIFEST%"=="1" echo     - nao achei o registro do jogo na Steam ^(appmanifest_%APPID%.acf^)
  if "%FALTA_PASTA%"=="1" echo     - a pasta indicada nao e a pasta do jogo registrada na Steam
  if "%FALTA_EXE%"=="1" echo     - nao achei o executavel HMY-Win64-Shipping.exe
  if "%FALTA_CONTAINERS%"=="1" echo     - os arquivos originais do jogo ^(HMY-Windows.pak/.ucas/.utoc^) nao estao completos na pasta Paks
  echo.
  echo   Instale ou repare o jogo pela Steam ^(Propriedades,
  echo   Arquivos instalados, Verificar integridade^) e tente de novo.
  echo   Nada foi alterado.
  goto sair
)

set "PAKS=%JOGO%\HMY\Content\Paks"

rem --- 3) backup de uma traducao anterior, se houver ---
set "TEM_ANTERIOR=0"
for %%E in (pak ucas utoc) do if exist "%PAKS%\HMY-Windows_P.%%E" set "TEM_ANTERIOR=1"
if "%TEM_ANTERIOR%"=="1" call :fazer_backup
if "%TEM_ANTERIOR%"=="1" if not defined BACKUP_OK goto sair

rem --- 4) copiar o trio novo ---
echo   Instalando a traducao...
set "COPIA_OK=1"
for %%E in (pak ucas utoc) do call :copiar_trio %%E
if "%COPIA_OK%"=="0" (
  echo.
  echo   Algo deu errado ao copiar os arquivos da traducao.
  if defined BACKUP echo   A versao anterior esta guardada em: %BACKUP%
  echo   Feche o jogo, se ele estiver aberto, e tente de novo.
  goto sair
)

rem guarda o caminho para o DESINSTALAR encontrar facil (se der)
call :gravar_caminho 2>nul

echo.
echo   ==============================================
echo     PRONTO! Traducao PT-BR instalada.
echo.
echo     Abra o jogo, va em Settings e selecione
echo     Deutsch - e la que o portugues mora.
echo.
echo     Para voltar ao ingles, selecione English:
echo     ele continua intacto, do jeitinho original.
echo.
echo     Se o jogo atualizar na Steam e a traducao
echo     sumir, e so rodar este instalador de novo.
echo     Para desfazer: DESINSTALAR.bat, nesta pasta.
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

:gravar_caminho
echo %JOGO%>"%~dp0caminho-do-jogo.txt"
goto :eof

:conferir_trio
if not exist "%ORIGEM%\HMY-Windows_P.%~1" set "TRIO_OK=0"
if exist "%ORIGEM%\HMY-Windows_P.%~1" for %%F in ("%ORIGEM%\HMY-Windows_P.%~1") do if "%%~zF"=="0" set "TRIO_OK=0"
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

rem pasta indicada na mao: pode ser a pasta do jogo, a pasta common,
rem a pasta steamapps ou a raiz da biblioteca.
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

rem raiz de biblioteca Steam: precisa do appmanifest do Harmony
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

rem raiz da Steam: ela mesma e biblioteca + as do libraryfolders.vdf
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

:validar_instalacao
set "VALIDO=1"
set "FALTA_MANIFEST=0"
set "FALTA_PASTA=0"
set "FALTA_EXE=0"
set "FALTA_CONTAINERS=0"
rem appmanifest presente e do Harmony mesmo
if not exist "%MANIFEST%" set "FALTA_MANIFEST=1"
if exist "%MANIFEST%" (
  findstr /c:"%APPID%" "%MANIFEST%" >nul 2>&1
  if errorlevel 1 set "FALTA_MANIFEST=1"
)
rem a pasta do jogo bate com o installdir registrado na Steam
rem (sub-rotina: dentro de bloco, %INST% expandiria antes da hora)
if "%FALTA_MANIFEST%"=="0" call :conferir_pasta
rem executavel do jogo
set "EXE_OK=0"
if exist "%JOGO%\HMY\Binaries\Win64\HMY-Win64-Shipping.exe" set "EXE_OK=1"
if "%EXE_OK%"=="0" for /r "%JOGO%\HMY" %%F in (HMY-Win64-Shipping.exe) do if exist "%%F" set "EXE_OK=1"
if "%EXE_OK%"=="0" set "FALTA_EXE=1"
rem containers originais presentes e com tamanho plausivel
rem (originais de hoje: pak ~109 MB, ucas ~6,3 GB, utoc ~7 MB;
rem  os minimos abaixo toleram atualizacoes do jogo)
call :tamanho_minimo "%JOGO%\HMY\Content\Paks\HMY-Windows.pak" 10485760
if errorlevel 1 set "FALTA_CONTAINERS=1"
call :tamanho_minimo "%JOGO%\HMY\Content\Paks\HMY-Windows.ucas" 104857600
if errorlevel 1 set "FALTA_CONTAINERS=1"
call :tamanho_minimo "%JOGO%\HMY\Content\Paks\HMY-Windows.utoc" 102400
if errorlevel 1 set "FALTA_CONTAINERS=1"
if "%FALTA_MANIFEST%"=="1" set "VALIDO=0"
if "%FALTA_PASTA%"=="1" set "VALIDO=0"
if "%FALTA_EXE%"=="1" set "VALIDO=0"
if "%FALTA_CONTAINERS%"=="1" set "VALIDO=0"
goto :eof

:conferir_pasta
set "INST="
for /f "tokens=4 delims=""" %%P in ('findstr /i /c:"installdir" "%MANIFEST%" 2^>nul') do set "INST=%%P"
for %%F in ("%JOGO%") do set "NOMEPASTA=%%~nxF"
if defined INST if /i not "%INST%"=="%NOMEPASTA%" set "FALTA_PASTA=1"
goto :eof

rem tamanho >= minimo, sem overflow com arquivo de varios GB:
rem compara primeiro a quantidade de digitos, depois o texto.
:tamanho_minimo
if not exist "%~1" exit /b 1
for %%F in ("%~1") do set "TAM=%%~zF"
if "%TAM%"=="0" exit /b 1
call :comprimento "%TAM%" LTAM
call :comprimento "%~2" LMIN
if %LTAM% gtr %LMIN% exit /b 0
if %LTAM% lss %LMIN% exit /b 1
if "%TAM%" geq "%~2" exit /b 0
exit /b 1

:comprimento
set "S=%~1"
set /a N=0
:comprimento_loop
if defined S set "S=%S:~1%" & set /a N+=1 & goto comprimento_loop
set "%~2=%N%"
goto :eof

:fazer_backup
call :carimbo
set "BACKUP_BASE=%JOGO%\backup-traducao-ptbr"
if not exist "%BACKUP_BASE%" mkdir "%BACKUP_BASE%"
set "BACKUP=%BACKUP_BASE%\%CARIMBO%"
set /a SUFIXO=1
:backup_nome_livre
if not exist "%BACKUP%" goto backup_nome_ok
set /a SUFIXO+=1
set "BACKUP=%BACKUP_BASE%\%CARIMBO%-%SUFIXO%"
goto backup_nome_livre
:backup_nome_ok
mkdir "%BACKUP%"
echo   Ja havia uma traducao instalada: guardando a anterior em
echo   %BACKUP%
for %%E in (pak ucas utoc) do if exist "%PAKS%\HMY-Windows_P.%%E" move /y "%PAKS%\HMY-Windows_P.%%E" "%BACKUP%\" >nul
set "BACKUP_OK=1"
for %%E in (pak ucas utoc) do if exist "%PAKS%\HMY-Windows_P.%%E" set "BACKUP_OK="
if not defined BACKUP_OK (
  echo.
  echo   Nao consegui guardar a traducao anterior ^(jogo aberto?^).
  echo   Feche o jogo e tente de novo. Nada foi sobrescrito:
  echo   o que ja foi movido esta em %BACKUP%
)
goto :eof

:carimbo
set "CARIMBO="
for /f "delims=" %%T in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd-HHmmss" 2^>nul') do set "CARIMBO=%%T"
if defined CARIMBO goto :eof
set "CARIMBO=%DATE%-%TIME%"
set "CARIMBO=%CARIMBO:/=-%"
set "CARIMBO=%CARIMBO::=-%"
set "CARIMBO=%CARIMBO: =%"
set "CARIMBO=%CARIMBO:.=%"
set "CARIMBO=%CARIMBO:,=%"
goto :eof

:copiar_trio
copy /y "%ORIGEM%\HMY-Windows_P.%~1" "%PAKS%\HMY-Windows_P.%~1" >nul
if errorlevel 1 set "COPIA_OK=0"
for %%F in ("%ORIGEM%\HMY-Windows_P.%~1") do set "TAM_ORIGEM=%%~zF"
set "TAM_DESTINO=0"
if exist "%PAKS%\HMY-Windows_P.%~1" for %%F in ("%PAKS%\HMY-Windows_P.%~1") do set "TAM_DESTINO=%%~zF"
if not "%TAM_ORIGEM%"=="%TAM_DESTINO%" set "COPIA_OK=0"
goto :eof
