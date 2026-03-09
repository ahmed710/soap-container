@echo off
setlocal ENABLEDELAYEDEXPANSION

REM ==============================
REM ENVIRONMENT CONFIG
REM ==============================

REM Change this to DEV / QA / PROD
set "ENV=DEV"

if /I "%ENV%"=="DEV"  set "BASE_URL=https://localhost:7244"
if /I "%ENV%"=="QA"   set "BASE_URL=https://localhost:7244"
if /I "%ENV%"=="PROD" set "BASE_URL=https://localhost:7244"

echo Running in %ENV% environment
echo Base URL = %BASE_URL%

REM ==============================
REM PATH CONFIG
REM ==============================

set "BASE_DIR=%~dp0"
set "SOAPUI_BIN=C:\Program Files\SmartBear\SoapUI-5.9.1\bin"

set "AUTH_SUITE=Authentication"
set "LOGIN_CASE=Login"

REM ==============================
REM TIMESTAMP + REPORTS
REM ==============================

for /f %%i in ('powershell -command "Get-Date -format yyyyMMdd_HHmmss"') do set TIMESTAMP=%%i

set "REPORTS_DIR=%BASE_DIR%reports_!TIMESTAMP!"
set "LOG_FILE=!REPORTS_DIR!\soapui.log"
set "ERROR_FILE=!REPORTS_DIR!\errors.txt"

if not exist "!REPORTS_DIR!" mkdir "!REPORTS_DIR!"

REM Create empty log file to avoid FINDSTR error
type nul > "!LOG_FILE!"

if not exist "%SOAPUI_BIN%" (
    echo ERROR: SoapUI bin not found.
    exit /b 1
)

cd /d "%SOAPUI_BIN%"

REM ==============================
REM EXECUTION LOOP
REM ==============================

for %%P in ("%BASE_DIR%*-soapui-project.xml") do (

    set "PROJECT_XML=%%~P"
    set "PROJECT_NAME=%%~nxP"

    echo.
    echo =================================================
    echo Running project: !PROJECT_NAME!
    echo =================================================

    REM -------- LOGIN --------
    echo Running LOGIN test case...

    call testrunner.bat ^
    -r -j ^
    -f "!REPORTS_DIR!" ^
    -PBASE_URL=%BASE_URL% ^
    -s "%AUTH_SUITE%" ^
    -c "%LOGIN_CASE%" ^
    "!PROJECT_XML!" >> "!LOG_FILE!" 2>&1

    set LOGIN_RESULT=!ERRORLEVEL!
    echo Login Exit Code = !LOGIN_RESULT!

    if NOT "!LOGIN_RESULT!"=="0" (
        call echo LOGIN  in %%PROJECT_NAME%% >> "!ERROR_FILE!"
        echo Stopping execution.
        exit /b !LOGIN_RESULT!
    )

    REM -------- FULL SUITE --------
    echo Running FULL test suite...

    call testrunner.bat ^
    -r -j ^
    -f "!REPORTS_DIR!" ^
    -PBASE_URL=%BASE_URL% ^
    "!PROJECT_XML!" >> "!LOG_FILE!" 2>&1

    set RESULT=!ERRORLEVEL!
    echo Exit Code = !RESULT!

    if NOT "!RESULT!"=="0" (
        echo Project !PROJECT_NAME! FAILED >> "!ERROR_FILE!"
        echo Stopping execution.
        exit /b !RESULT!
    )
)

REM ==============================
REM ERROR SCAN
REM ==============================

for /f "tokens=* delims=" %%i in ('findstr /i "ERROR FAILED EXCEPTION" "!LOG_FILE!"') do (
    echo %%i >> "!ERROR_FILE!"
)

echo.
echo =================================
echo EXECUTION FINISHED
echo Reports: !REPORTS_DIR!
echo =================================

exit /b 0
