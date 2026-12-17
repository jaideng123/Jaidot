@echo off
setlocal enabledelayedexpansion

rem Source bin dir: repo root (3 levels up from this script, or REPO_ROOT env override).
if not defined REPO_ROOT set "REPO_ROOT=%~dp0..\..\.."
set "SRC=%REPO_ROOT%\bin"

rem Destination: 1st arg > TEMPLATE_DEST env > default ball-mover engine dir.
set "DEST=%~1"
if not defined DEST set "DEST=%TEMPLATE_DEST%"
if not defined DEST set "DEST=C:\Users\JJJai\Documents\Godot Projects\ball-mover\engine"

set "TPL=%DEST%\export_templates"

if not exist "%TPL%" mkdir "%TPL%"

set "MISSING=0"

echo Copying Windows editor...
call :copy "%SRC%\godot.windows.editor.x86_64.exe" "%DEST%\"
call :copy "%SRC%\godot.windows.editor.x86_64.console.exe" "%DEST%\"

echo Copying Windows templates...
call :copy "%SRC%\godot.windows.template_debug.x86_64.exe" "%TPL%\"
call :copy "%SRC%\godot.windows.template_debug.x86_64.console.exe" "%TPL%\"
call :copy "%SRC%\godot.windows.template_release.x86_64.exe" "%TPL%\"
call :copy "%SRC%\godot.windows.template_release.x86_64.console.exe" "%TPL%\"

echo Copying Android templates...
call :copy "%SRC%\android_debug.apk" "%TPL%\"
call :copy "%SRC%\android_release.apk" "%TPL%\"
call :copy "%SRC%\android_source.zip" "%TPL%\"

echo Copying Web templates...
call :copy "%SRC%\godot.web.template_release.wasm32.nothreads.dlink.zip" "%TPL%\"
call :copy "%SRC%\godot.web.template_debug.wasm32.nothreads.dlink.zip" "%TPL%\"

echo Done. Missing: %MISSING%
exit /b %MISSING%

:copy
if exist %1 (
    copy /y %1 %2 >nul && echo   OK  %~nx1 || (echo   FAIL %~nx1 & exit /b 1)
) else (
    echo   MISSING %~nx1
    set /a MISSING+=1
)
exit /b 0