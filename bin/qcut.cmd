@echo off
setlocal DisableDelayedExpansion
if /i "%~1"=="--help" goto help
if /i "%~1"=="-h" goto help
if /i "%~1"=="help" goto help

set "REPO=%~dp0.."
set "LAUNCH=%REPO%\scripts\qcut-launch.py"
if not exist "%LAUNCH%" (
    echo qcut: no scripts directory found next to the launcher 1>&2
    exit /b 1
)
if defined QCUT_VENV (
    if exist "%QCUT_VENV%\Scripts\python.exe" (
        "%QCUT_VENV%\Scripts\python.exe" -X utf8 "%LAUNCH%" %*
        exit /b
    )
    if exist "%QCUT_VENV%" (
        "%QCUT_VENV%" -X utf8 "%LAUNCH%" %*
        exit /b
    )
    echo qcut: QCUT_VENV is neither a venv dir nor an executable 1>&2
    exit /b 1
)
if exist "%REPO%\.venv\Scripts\python.exe" (
    "%REPO%\.venv\Scripts\python.exe" -X utf8 "%LAUNCH%" %*
    exit /b
)
where py.exe >nul 2>&1
if not errorlevel 1 (
    py -3 -X utf8 "%LAUNCH%" %*
    exit /b
)
python -X utf8 "%LAUNCH%" %*
exit /b

:help
echo qcut                     launch the interactive TUI
echo qcut sync [--full]       index Qoder CN transcripts
echo qcut stats              usage summary
echo qcut env                token capture instructions
echo qcut health             database and source check
echo qcut stats --help       headless commands and options
exit /b 0
