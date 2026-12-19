@echo off
setlocal
cd /d "%~dp0"
set "BUILD_RESULT=1"

rem Use the active developer environment, or find an installed C/C++ toolchain.
where cl.exe >nul 2>&1
if not errorlevel 1 goto compile
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" goto missing_compiler
set "VSINSTALL="
for /f "usebackq delims=" %%I in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSINSTALL=%%I"
if not defined VSINSTALL goto missing_compiler
call "%VSINSTALL%\VC\Auxiliary\Build\vcvars64.bat"
if errorlevel 1 goto done
where cl.exe >nul 2>&1
if errorlevel 1 goto missing_compiler

:compile
for %%D in (console web test release) do if not exist "build\%%D" mkdir "build\%%D"
set "COMMON=src\common.c src\user.c src\access.c src\course.c src\assignment.c src\grade.c src\message.c"
echo [1/3] Building console application...
cl /nologo /std:c11 /utf-8 /W3 /Isrc /Fo:build\console\ /Fe:build\release\smart_teaching.exe src\main.c %COMMON%
if errorlevel 1 goto done
echo [2/3] Building web application...
cl /nologo /std:c11 /utf-8 /W3 /Isrc /Fo:build\web\ /Fe:build\release\smart_teaching_web.exe src\web_main.c src\webserver.c %COMMON%
if errorlevel 1 goto done
echo [3/3] Building user tests...
cl /nologo /std:c11 /utf-8 /W3 /Isrc /Fo:build\test\ /Fe:build\release\test_user.exe tests\test_user.c src\common.c src\user.c src\access.c
if errorlevel 1 goto done
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install_build.ps1"
if errorlevel 1 goto done
set "BUILD_RESULT=0"
echo Build succeeded. Run start_web.bat to open the web application.
goto done

:missing_compiler
echo ERROR: Microsoft C/C++ compiler was not found.
echo Open Visual Studio Installer and install Desktop development with C++.

:done
if not "%BUILD_RESULT%"=="0" echo Build failed. Read the error messages above.
if /i not "%~1"=="--no-pause" pause
exit /b %BUILD_RESULT%
