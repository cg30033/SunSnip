@echo off
echo =========================================================
echo   Java Detection Check
echo =========================================================
echo.

echo --- Checking PATH for java ---
where java 2>&1

echo.
echo --- Checking JAVA_HOME ---
echo JAVA_HOME=%JAVA_HOME%

echo.
echo --- Checking ALL common install locations ---
for %%D in (
    "C:\Program Files\Java"
    "C:\Program Files\Eclipse Adoptium"
    "C:\Program Files\Eclipse Foundation"
    "C:\Program Files\Microsoft"
    "C:\Program Files\Amazon Corretto"
    "C:\Program Files\BellSoft"
    "C:\Program Files\Zulu"
    "C:\Program Files\OpenJDK"
    "C:\Program Files\jdk"
    "C:\Program Files\Temurin"
) do (
    if exist "%%D" (
        echo FOUND folder: %%D
        dir /b "%%D" 2>nul
    )
)

echo.
echo --- Searching entire Program Files for java.exe ---
where /r "C:\Program Files" java.exe 2>nul
where /r "C:\Program Files (x86)" java.exe 2>nul

echo.
echo --- Registry check for JDK ---
reg query "HKLM\SOFTWARE\JavaSoft\JDK" 2>&1
reg query "HKLM\SOFTWARE\Eclipse Adoptium" 2>&1
reg query "HKLM\SOFTWARE\Microsoft\JDK" 2>&1

echo.
echo --- Done. Copy and paste this output to Claude ---
pause
