@echo off
setlocal ENABLEEXTENSIONS

echo.
echo === EVO3X SunSnip Icon Generator ===
echo.

:: ── Find ImageMagick ─────────────────────────────────────────
:: Try PATH first, then the known install location
set MAGICK_CMD=
where magick >nul 2>&1 && set MAGICK_CMD=magick

if "%MAGICK_CMD%"=="" (
    if exist "C:\Program Files\ImageMagick-7.1.2-Q16-HDRI\magick.exe" (
        set MAGICK_CMD=C:\Program Files\ImageMagick-7.1.2-Q16-HDRI\magick.exe
    )
)

if "%MAGICK_CMD%"=="" (
    echo ERROR: ImageMagick not found.
    echo Expected at: C:\Program Files\ImageMagick-7.1.2-Q16-HDRI\magick.exe
    echo Please check your installation path and update this script if different.
    pause
    exit /b 1
)
echo Found ImageMagick: %MAGICK_CMD%

:: ── Find the source icon ─────────────────────────────────────
set SCRIPT_DIR=%~dp0
set REPO_ROOT=%SCRIPT_DIR%..\..
set ICON_SRC=%REPO_ROOT%src\main\resources\img\app-icon-64.png
set ICON_OUT=%SCRIPT_DIR%SunSnip.ico

echo Source: %ICON_SRC%
echo Output: %ICON_OUT%
echo.

if not exist "%ICON_SRC%" (
    echo ERROR: Source PNG not found at:
    echo   %ICON_SRC%
    echo Make sure you are running this from inside the Ginj repo.
    pause
    exit /b 1
)

:: ── Generate .ico ────────────────────────────────────────────
echo Generating SunSnip.ico...
"%MAGICK_CMD%" "%ICON_SRC%" -define icon:auto-resize=256,128,64,48,32,24,16 "%ICON_OUT%"

if errorlevel 1 (
    echo.
    echo ERROR: ImageMagick conversion failed.
    pause
    exit /b 1
)

if not exist "%ICON_OUT%" (
    echo ERROR: Output file was not created.
    pause
    exit /b 1
)

echo.
echo SUCCESS: SunSnip.ico created.
echo.

endlocal
