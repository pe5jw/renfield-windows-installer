@echo off
setlocal enabledelayedexpansion
title Renfield Terminal - Windows Installer

echo ================================================
echo  Renfield Terminal - Multi-Multi Server Installer
echo ================================================
echo.

set BASE=%~dp0
set SRC=%BASE%src
set DIST=%BASE%dist

git --version >nul 2>&1
if errorlevel 1 ( echo ERROR: Git not found - https://git-scm.com/download/win & pause & exit /b 1 )
python --version >nul 2>&1
if errorlevel 1 ( echo ERROR: Python not found - https://www.python.org & pause & exit /b 1 )

echo [1/7] Installing dependencies...
pip install pyinstaller adif_io PyQt6 textual requests
if errorlevel 1 ( echo ERROR & pause & exit /b 1 )
echo OK.
echo.

echo [2/7] Fetching Not1MM source (for plugins and lib)...
if exist "%SRC%\not1mm\.git" (
    cd "%SRC%\not1mm" & git pull & cd "%BASE%"
) else (
    mkdir "%SRC%" 2>nul
    git clone https://github.com/mbridak/not1mm.git "%SRC%\not1mm"
)
if errorlevel 1 ( echo ERROR & pause & exit /b 1 )
echo OK.
echo.

echo [3/7] Fetching Renfield source...
if exist "%SRC%\renfield\.git" (
    cd "%SRC%\renfield" & git pull & cd "%BASE%"
) else (
    git clone https://github.com/mbridak/renfield.git "%SRC%\renfield"
)
if errorlevel 1 ( echo ERROR & pause & exit /b 1 )
echo OK.
echo.

echo [4/7] Applying patches...
cd "%BASE%"
python patch_renfield.py
python patch_fsutils_renfield.py
echo OK.
echo.

echo [5/7] Installing...
cd "%SRC%\not1mm" & pip install -e . & cd "%BASE%"
cd "%SRC%\renfield" & pip install -e . & cd "%BASE%"
echo OK.
echo.

echo [6/7] Determining paths...
set NOT1MM_DIR=%SRC%\not1mm\not1mm
set RENFIELD_DIR=%SRC%\renfield\renfield
for /f "delims=" %%i in ('python -c "import adif_io, os; print(os.path.dirname(adif_io.__file__))"') do set ADIF_IO_DIR=%%i
echo not1mm  : %NOT1MM_DIR%
echo renfield: %RENFIELD_DIR%
echo adif_io : %ADIF_IO_DIR%
echo.

echo [7/7] Building Renfield Terminal...
python -m PyInstaller ^
    --onedir --console --name renfield ^
    --distpath "%DIST%" ^
    --workpath "%BASE%build\renfield" ^
    --specpath "%BASE%build" ^
    --add-data "%NOT1MM_DIR%\data;not1mm/data" ^
    --add-data "%NOT1MM_DIR%\plugins;not1mm/plugins" ^
    --add-data "%RENFIELD_DIR%\plugins;renfield/plugins" ^
    --add-data "%ADIF_IO_DIR%;adif_io" ^
    --hidden-import renfield --hidden-import not1mm ^
    --hidden-import not1mm.lib --hidden-import not1mm.lib.plugin_common ^
    --hidden-import not1mm.lib.version --hidden-import adif_io ^
    --hidden-import textual --hidden-import textual.app ^
    --hidden-import textual.widgets --hidden-import textual.containers ^
    --hidden-import PyQt6 --hidden-import PyQt6.QtWidgets ^
    --hidden-import PyQt6.QtCore --hidden-import PyQt6.QtGui ^
    --hidden-import sqlite3 --hidden-import requests ^
    --collect-all renfield --collect-all not1mm ^
    --collect-all adif_io --collect-all textual ^
    "%RENFIELD_DIR%\__main__.py"
if errorlevel 1 ( echo ERROR: build failed & pause & exit /b 1 )

copy "%BASE%Start_Renfield.bat" "%DIST%\renfield\Start_Renfield.bat"

echo.
echo ================================================
echo  Done! Start: dist\renfield\Start_Renfield.bat
echo ================================================
pause
