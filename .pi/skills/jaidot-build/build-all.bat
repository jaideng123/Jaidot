@echo off
setlocal

rem Parallel job count = CPU core count (fallback 16).
set "NCORES=16"
for /f %%i in ('powershell -NoProfile -Command "(Get-CimInstance Win32_Processor).NumberOfCores"') do set "NCORES=%%i"

rem Repo root defaults to 3 levels up from this script; override with REPO_ROOT env var.
if not defined REPO_ROOT set "REPO_ROOT=%~dp0..\..\.."
pushd "%REPO_ROOT%" || (echo REPO_ROOT not found: %REPO_ROOT% & exit /b 1)

rem Web builds need Emscripten. Set EMSDK to the emsdk dir, or put emsdk_env.bat on PATH.
if defined EMSDK (
    call "%EMSDK%\emsdk_env.bat" >nul 2>&1
) else (
    for /f "delims=" %%i in ('where emsdk_env.bat 2^>nul') do call "%%i" >nul 2>&1
)

echo Building with -j%NCORES%

scons -j%NCORES%

scons -j%NCORES% platform=windows
scons -j%NCORES% platform=windows target=template_debug arch=x86_64
scons -j%NCORES% platform=windows target=template_release arch=x86_64
rem CLI --path testing only (templates reject --path without this flag):
rem scons -j%NCORES% platform=windows target=template_debug arch=x86_64 disable_path_overrides=no

scons -j%NCORES% platform=android target=template_debug arch=arm32
scons -j%NCORES% platform=android target=template_debug arch=arm64 generate_android_binaries=yes
scons -j%NCORES% platform=android target=template_release arch=arm32
scons -j%NCORES% platform=android target=template_release arch=arm64
scons -j%NCORES% platform=android target=template_release arch=x86_32
scons -j%NCORES% platform=android target=template_release arch=x86_64 generate_android_binaries=yes

scons -j%NCORES% platform=android arch=arm32 production=yes target=editor
scons -j%NCORES% platform=android arch=arm64 production=yes target=editor
scons -j%NCORES% platform=android arch=x86_32 production=yes target=editor
scons -j%NCORES% platform=android arch=x86_64 production=yes target=editor generate_android_binaries=yes

scons -j%NCORES% platform=web target=template_release threads=no dlink_enabled=yes
scons -j%NCORES% platform=web target=template_debug threads=no dlink_enabled=yes