@echo off
setlocal EnableExtensions

set "EXE_PATH=%~1"
set "PROJ_DIR=%~2"
set "DEST_DIR=%~3"

if "%EXE_PATH%"=="" (
    echo [publish] ERREUR: chemin de l'executable manquant.
    exit /b 1
)
if "%DEST_DIR%"=="" (
    echo [publish] ERREUR: repertoire cible manquant.
    exit /b 1
)

rem Supprime l'éventuel backslash final sur DEST_DIR
if "%DEST_DIR:~-1%"=="\" set "DEST_DIR=%DEST_DIR:~0,-1%"

if not exist "%DEST_DIR%" (
    mkdir "%DEST_DIR%" || exit /b 1
)

echo [publish] Copie de "%EXE_PATH%" vers "%DEST_DIR%\"
copy /Y "%EXE_PATH%" "%DEST_DIR%\" >nul || exit /b 1

rem --- Exemples de fichiers / dossiers annexes à copier si présents ---

rem 1. Fichier de configuration par défaut à la racine du projet
if exist "%PROJ_DIR%config.ini" (
    echo [publish] Copie de config.ini
    copy /Y "%PROJ_DIR%config.ini" "%DEST_DIR%\" >nul || exit /b 1
)

rem 2. Dossier de données / ressources du projet
if exist "%PROJ_DIR%data" (
    echo [publish] Synchronisation du dossier data
    robocopy "%PROJ_DIR%data" "%DEST_DIR%\data" /E /XO /NFL /NDL /NJH /NJS /NC /NS
    if errorlevel 8 (
        echo [publish] ERREUR robocopy sur data.
        exit /b 1
    )
)

rem 3. DLL éventuelles placées à côté de l'exe dans bin\release
rem 3. Dossier de messages (messages.txt, rendered.txt, ...)
if exist "%PROJ_DIR%en" (
    echo [publish] Synchronisation du dossier en
    robocopy "%PROJ_DIR%en" "%DEST_DIR%\en" /E /XO /NFL /NDL /NJH /NJS /NC /NS
    if errorlevel 8 (
        echo [publish] ERREUR robocopy sur en.
        exit /b 1
    )
)

for %%F in ("%~dp1*.dll") do (
    echo [publish] Copie de %%~nxF
    copy /Y "%%F" "%DEST_DIR%\" >nul || exit /b 1
)

echo [publish] Termine avec succes.
exit /b 0
