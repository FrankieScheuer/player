@echo off
rem Compila o Joga Nuvem Player (Windows x64, Release) e monta build\JogaNuvemPlayer\.
rem
rem Precisa no PATH: cl.exe (MSVC x64), qmake.exe e windeployqt.exe do Qt 6 (msvc2022_64).
rem jom.exe e opcional (sem ele usa nmake.exe).
rem Antes, na raiz do repositorio:
rem   git submodule update --init --recursive
rem   powershell -ExecutionPolicy Bypass -File setup-deps.ps1
rem
rem Variaveis opcionais:
rem   OUT_ROOT   pasta de saida (padrao: <repo>\build)
rem   JN_REDIST  pasta com Microsoft.VC*.CRT (padrao: %VCToolsRedistDir%x64, definido pelo vcvars)
setlocal EnableDelayedExpansion

set "SRC=%~dp0.."
for %%i in ("%SRC%") do set "SRC=%%~fi"
if not defined OUT_ROOT set "OUT_ROOT=%SRC%\build"
set "OBJ=%OUT_ROOT%\obj"
set "OUT=%OUT_ROOT%\JogaNuvemPlayer"

where /q cl.exe || (echo cl.exe nao encontrado. Abra um prompt do MSVC x64. & exit /b 1)
where /q qmake.exe || (echo qmake.exe nao encontrado. Coloque o bin do Qt no PATH. & exit /b 1)
if not exist "%SRC%\libs\windows\lib\x64" (echo Rode setup-deps.ps1 antes. & exit /b 1)

set CFLAGS=/GL
set CXXFLAGS=/GL
set LDFLAGS=/LTCG

if not exist "%OBJ%" mkdir "%OBJ%"
pushd "%OBJ%"
qmake.exe "%SRC%\moonlight-qt.pro" || goto ErrorPop
where /q jom.exe
if !ERRORLEVEL! EQU 0 (set MAKE=jom.exe) else (set MAKE=nmake.exe)
!MAKE! release || goto ErrorPop
popd

set "EXE=%OBJ%\app\release\JogaNuvemPlayer.exe"
if not exist "%EXE%" (echo JogaNuvemPlayer.exe nao foi gerado. & goto Error)

if exist "%OUT%" rmdir /s /q "%OUT%"
mkdir "%OUT%"
copy /y "%SRC%\libs\windows\lib\x64\*.dll" "%OUT%" >nul || goto Error
copy /y "%OBJ%\AntiHooking\release\AntiHooking.dll" "%OUT%" >nul || goto Error
copy /y "%SRC%\app\SDL_GameControllerDB\gamecontrollerdb.txt" "%OUT%" >nul || goto Error
copy /y "%EXE%" "%OUT%" >nul || goto Error

set WDQ=--no-system-d3d-compiler --no-system-dxc-compiler --skip-plugin-types qmltooling,generic --no-ffmpeg --force-openssl
set WDQ=!WDQ! --no-quickcontrols2fusion --no-quickcontrols2imagine --no-quickcontrols2universal
set WDQ=!WDQ! --no-quickcontrols2fusionstyleimpl --no-quickcontrols2imaginestyleimpl --no-quickcontrols2universalstyleimpl --no-quickcontrols2windowsstyleimpl --no-quickcontrols2fluentwinui3styleimpl
windeployqt.exe --dir "%OUT%" --release --qmldir "%SRC%\app\gui" --no-opengl-sw --no-compiler-runtime --no-sql !WDQ! "%OUT%\JogaNuvemPlayer.exe" || goto Error

for %%d in (Fusion Imagine Universal Windows FluentWinUI3) do if exist "%OUT%\qml\QtQuick\Controls\%%d" rmdir /s /q "%OUT%\qml\QtQuick\Controls\%%d"
if exist "%OUT%\qml\QtQuick\NativeStyle" rmdir /s /q "%OUT%\qml\QtQuick\NativeStyle"
if exist "%OUT%\icuuc.dll" del "%OUT%\icuuc.dll"

rem Runtime do Visual C++ ao lado do exe: o jogador nao instala nada.
if not defined JN_REDIST if defined VCToolsRedistDir set "JN_REDIST=%VCToolsRedistDir%x64"
if not defined JN_REDIST (echo Defina JN_REDIST com a pasta do runtime do Visual C++. & goto Error)
set FOUND=
for /d %%c in ("%JN_REDIST%\Microsoft.VC*.CRT") do (copy /y "%%c\*.dll" "%OUT%" >nul && set FOUND=1)
if not defined FOUND (echo Runtime do Visual C++ nao encontrado em %JN_REDIST%. & goto Error)

copy /y "%SRC%\LICENSE" "%OUT%\LICENSE.txt" >nul || goto Error
copy /y "%SRC%\NOTICE.txt" "%OUT%\NOTICE.txt" >nul || goto Error

echo Build OK: %OUT%
exit /b 0

:ErrorPop
popd
:Error
echo Build falhou.
exit /b 1
