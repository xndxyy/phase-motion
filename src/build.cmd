@echo off
setlocal
cd /d "%~dp0.."
set "PATH=%SystemRoot%\System32;%SystemRoot%;%SystemRoot%\System32\WindowsPowerShell\v1.0;%PATH%"
set "PATHEXT=.COM;.EXE;.BAT;.CMD"
if not exist work mkdir work
if defined VCBUILD goto activate
if defined VCToolsInstallDir if /i "%VSCMD_ARG_TGT_ARCH%"=="x64" goto compile
set "LOCATOR=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%LOCATOR%" goto missing
for /f "usebackq delims=" %%I in (`"%LOCATOR%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VCBUILD=%%I\VC\Auxiliary\Build\vcvars64.bat"
:activate
if not exist "%VCBUILD%" goto missing
call "%VCBUILD%" >nul
if errorlevel 1 exit /b 2
:compile
cl /nologo /W3 /std:c++17 /EHsc /O2 /fp:precise /Fo:work\ /Fe:work\projector.exe src\projector.cpp /link /INCREMENTAL:NO d3d11.lib dxgi.lib d3dcompiler.lib
exit /b %errorlevel%
:missing
echo Use an x64 Native Tools prompt or set VCBUILD to the path of vcvars64.bat.
exit /b 2
