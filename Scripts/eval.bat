@echo off
setlocal EnableExtensions
pushd "%~dp0"

rem ---------------------------------------------------------------------------
rem eval.bat
rem Lance CREval sur un rapport .cr : controle, applique les ordres et ecrit
rem le CR du tour suivant.
rem
rem Sorties par defaut (gerees par CREval) :
rem   output\<input>-evaluated.cr
rem   output\<input>-evaluated-orders-result.txt
rem
rem Usage :
rem   eval.bat mon-rapport.cr                -> rapport obligatoire
rem   eval.bat mon-rapport.cr o1.txt o2.txt  -> + fichiers d'ordres
rem ---------------------------------------------------------------------------

set "CREVAL=%~dp0CREval.exe"
set "HIERARCHY=%~dp0eressea.crh"

rem Premier argument obligatoire = rapport d'entree.
if "%~1"=="" goto :usage
set "INPUT=%~f1"
shift

rem Les arguments suivants sont des fichiers d'ordres facultatifs.
set "ORDERS="
:collect_orders
if "%~1"=="" goto :checks
set "ORDERS=%ORDERS% "%~1""
shift
goto :collect_orders

:usage
echo Usage: eval.bat ^<rapport.cr^> [fichier-ordres ...]
echo.
echo Exemple: eval.bat 1474-tLwn-test.cr
goto :fail

:checks
if not exist "%CREVAL%" (
  echo CREval.exe not found: "%CREVAL%"
  goto :fail
)
if not exist "%INPUT%" (
  echo Input report not found: "%INPUT%"
  goto :fail
)
if not exist "%HIERARCHY%" (
  echo Hierarchy file not found: "%HIERARCHY%"
  goto :fail
)
if not defined ECHECKPATH (
  echo Set ECHECKPATH to the folder containing the CheckOrders locale data.
  goto :fail
)

echo Input      : %INPUT%
echo Hierarchy  : %HIERARCHY%
echo Output dir : %~dp0output
echo.

"%CREVAL%" -l -C -w6 -f "%INPUT%" -H "%HIERARCHY%" -P "%ECHECKPATH%" -i "%~dp0" %ORDERS%
set "RC=%ERRORLEVEL%"

rem Les noms de sortie suivent les valeurs par defaut de CREval.
for %%F in ("%INPUT%") do set "BASENAME=%%~nF"
set "OUTPUT_CR=%~dp0output\%BASENAME%-evaluated.cr"
set "OUTPUT_TXT=%~dp0output\%BASENAME%-evaluated-orders-result.txt"

rem CREval renvoie -42 quand aucune unite avec ordres n'a ete lue ; le CR
rem est malgre tout ecrit. On verifie donc le fichier de sortie.
if not exist "%OUTPUT_CR%" (
  echo.
  echo CREval failed: "%OUTPUT_CR%" was not created.
  goto :fail
)

echo.
echo CR projete : %OUTPUT_CR%
echo Rapport    : %OUTPUT_TXT%
echo Code       : %RC%
popd
exit /b 0

:fail
set "RC=%ERRORLEVEL%"
if "%RC%"=="0" set "RC=1"
popd
exit /b %RC%
