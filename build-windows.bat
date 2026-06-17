@echo off
setlocal ENABLEEXTENSIONS
title EVO3X SunSnip Windows Build

:: ── Always run from the folder this script lives in ──────────
:: This fixes the issue where double-clicking sets CWD to system32
cd /d "%~dp0"

:: ── Setup log file ────────────────────────────────────────────
set LOG=%~dp0build-log.txt
echo. > "%LOG%"
echo ========================================================= >> "%LOG%"
echo   EVO3X SunSnip Build Log >> "%LOG%"
echo   %DATE% %TIME% >> "%LOG%"
echo ========================================================= >> "%LOG%"
echo. >> "%LOG%"

echo.
echo =========================================================
echo   EVO3X SunSnip Windows Build
echo   Log file: %LOG%
echo =========================================================
echo.

:: ── Helper macro: log and print ───────────────────────────────
:: Usage: call :log "message"
goto :start

:log
echo %~1
echo %~1 >> "%LOG%"
goto :eof

:logerr
echo ERROR: %~1
echo ERROR: %~1 >> "%LOG%"
goto :eof

:start

:: ── Step 0: Check we are in the right directory ───────────────
call :log "[0/6] Checking working directory..."
call :log "      Running from: %CD%"
if not exist "pom.xml" (
    call :logerr "pom.xml not found in current directory."
    call :logerr "You must run this script from the ROOT of the repo."
    call :logerr "Example: cd C:\path\to\SunSnip then build-windows.bat"
    goto :fail
)
call :log "      pom.xml found OK."
echo.

:: ── Step 1: Check Java ────────────────────────────────────────
call :log "[1/6] Checking Java..."

:: First try PATH
where java >> "%LOG%" 2>&1
if errorlevel 1 (
    :: Not on PATH - search common install locations
    call :log "      java not on PATH, searching common locations..."
    set JAVA_FOUND=
    for %%D in (
        "C:\Program Files\Eclipse Adoptium"
        "C:\Program Files\Eclipse Foundation"
        "C:\Program Files\Java"
        "C:\Program Files\OpenJDK"
        "C:\Program Files\Microsoft"
        "C:\Program Files\Amazon Corretto"
        "C:\Program Files\Zulu"
        "C:\Program Files\BellSoft"
        "C:\Users\admin\AppData\Local\Programs\Eclipse Adoptium"
        "C:\Users\%USERNAME%\AppData\Local\Programs\Eclipse Adoptium"
    ) do (
        if exist "%%D" (
            for /d %%J in ("%%~D\jdk*") do (
                if exist "%%J\bin\java.exe" (
                    call :log "      Found JDK at: %%J"
                    set "JAVA_HOME=%%J"
                    set "PATH=%%J\bin;%PATH%"
                    set JAVA_FOUND=1
                )
            )
        )
    )
    if not defined JAVA_FOUND (
        call :logerr "Java not found anywhere on this system."
        call :logerr "Install JDK 17+ from https://adoptium.net/"
        call :logerr "During install tick: Add to PATH + Set JAVA_HOME"
        goto :fail
    )
)
for /f "tokens=*" %%i in ('java -version 2^>^&1') do (
    call :log "      %%i"
)

where jpackage >> "%LOG%" 2>&1
if errorlevel 1 (
    call :logerr "jpackage not found - you have a JRE not a JDK."
    call :logerr "Install full JDK 17 from https://adoptium.net/"
    goto :fail
)
call :log "      jpackage found OK."
echo.

:: ── Step 2: Check Maven ───────────────────────────────────────
call :log "[2/6] Checking Maven..."
where mvn >> "%LOG%" 2>&1
if errorlevel 1 (
    call :logerr "mvn not found on PATH."
    call :logerr "Install Maven from https://maven.apache.org/download.cgi"
    call :logerr "Then add Maven bin\ to your PATH environment variable."
    goto :fail
)
for /f "tokens=*" %%i in ('mvn -version 2^>^&1') do (
    call :log "      %%i"
    goto :mvn_ok
)
:mvn_ok
call :log "      Maven found OK."
echo.

:: ── Step 3: Check ImageMagick ─────────────────────────────────
call :log "[3/6] Checking ImageMagick..."
set MAGICK_CMD=
where magick >> "%LOG%" 2>&1 && set MAGICK_CMD=magick
if "%MAGICK_CMD%"=="" (
    if exist "C:\Program Files\ImageMagick-7.1.2-Q16-HDRI\magick.exe" (
        set "MAGICK_CMD=C:\Program Files\ImageMagick-7.1.2-Q16-HDRI\magick.exe"
        call :log "      Found at: C:\Program Files\ImageMagick-7.1.2-Q16-HDRI\magick.exe"
    )
)
if "%MAGICK_CMD%"=="" (
    call :logerr "ImageMagick not found at PATH or default install location."
    call :logerr "Expected: C:\Program Files\ImageMagick-7.1.2-Q16-HDRI\magick.exe"
    call :logerr "Download from https://imagemagick.org/script/download.php#windows"
    goto :fail
)
call :log "      ImageMagick OK: %MAGICK_CMD%"
echo.

:: ── Step 4: Generate icon ─────────────────────────────────────
call :log "[4/6] Generating icon..."
set ICON_SRC=%~dp0src\main\resources\img\app-icon-64.png
set ICON_OUT=%~dp0packaging\icons\SunSnip.ico

call :log "      Source PNG : %ICON_SRC%"
call :log "      Output ICO : %ICON_OUT%"

if not exist "%ICON_SRC%" (
    call :logerr "Source PNG not found: %ICON_SRC%"
    goto :fail
)

if exist "%ICON_OUT%" (
    call :log "      SunSnip.ico already exists, skipping."
) else (
    call :log "      Running ImageMagick..."
    "%MAGICK_CMD%" "%ICON_SRC%" -define icon:auto-resize=256,128,64,48,32,24,16 "%ICON_OUT%" >> "%LOG%" 2>&1
    if errorlevel 1 (
        call :logerr "ImageMagick conversion failed. See log for details."
        goto :fail
    )
    if not exist "%ICON_OUT%" (
        call :logerr "ICO file was not created despite no error."
        goto :fail
    )
    call :log "      Icon created OK."
)
echo.

:: ── Step 5: Maven build ───────────────────────────────────────
call :log "[5/6] Running Maven build (compile + SunSnip.jar)..."
call :log "      This may take a few minutes on first run."
call :log "      Full Maven output follows:"
echo. >> "%LOG%"

call mvn clean package >> "%LOG%" 2>&1
if errorlevel 1 (
    call :logerr "Maven build FAILED. Full output is in build-log.txt"
    call :logerr "Common causes:"
    call :logerr "  - No internet on first run (Maven downloads dependencies)"
    call :logerr "  - Wrong Java version"
    call :logerr "  - Source code errors"
    goto :fail
)
call :log "      Maven build OK."
echo.

:: ── Step 6: jpackage installer ───────────────────────────────
call :log "[6/6] Building installer (jpackage)..."
echo. >> "%LOG%"

call mvn verify -P package-windows >> "%LOG%" 2>&1
if errorlevel 1 (
    call :logerr "jpackage FAILED. Full output is in build-log.txt"
    call :logerr "Common causes:"
    call :logerr "  - WiX not installed (needed for EXE type)"
    call :logerr "  - Try changing pom.xml type from EXE to MSI"
    call :logerr ""
    call :logerr "You can still test right now with:"
    call :logerr "  java -jar target\SunSnip.jar"
    goto :fail
)

:: ── Success ───────────────────────────────────────────────────
echo.
call :log "========================================================="
call :log "  BUILD SUCCESSFUL"
echo. >> "%LOG%"
echo Files in target\installer: >> "%LOG%"
dir /b target\installer\ >> "%LOG%" 2>&1
call :log "  See build-log.txt for full details."
call :log "========================================================="
echo.
echo Installer output:
dir /b target\installer\ 2>nul
echo.
echo To test without installing:
echo   java -jar target\SunSnip.jar
echo.
if exist "target\installer" explorer target\installer
goto :end

:: ── Fail handler ─────────────────────────────────────────────
:fail
echo.
echo =========================================================
echo   BUILD FAILED — open build-log.txt for full details
echo =========================================================
echo.
echo Quick open: notepad "%LOG%"
echo.
notepad "%LOG%"
exit /b 1

:end
pause
endlocal
