@echo off
setlocal enabledelayedexpansion

set "SCRIPT_DIR=%~dp0"
set "HANDOFF=%SCRIPT_DIR%selected_fix.dat"

if not exist "%HANDOFF%" (
    echo No selection found. Run diagnose.vbs first.
    goto :eof
)

for /f "usebackq tokens=1* delims==" %%A in ("%HANDOFF%") do set "%%A=%%B"

echo.
echo Symptom:  %symptom%
echo Fix type: %fix_type%
echo.

if "%fix_type%"=="install-dependency" goto :install_dependency
if "%fix_type%"=="set-compat-flag" goto :set_compat_flag
if "%fix_type%"=="reinstall-driver" goto :reinstall_driver
if "%fix_type%"=="refetch-installer" goto :refetch_installer
if "%fix_type%"=="use-alternative" goto :use_alternative

echo Unknown fix_type: %fix_type%
goto :eof

:install_dependency
echo Install dependency: %dependency_name%
echo From: %download_url%
echo Args: %install_args%
set /p confirm=Proceed? [y/N]:
if /i not "%confirm%"=="y" (echo Skipped. & goto :eof)

set "DEST=%TEMP%\legacyfix_dep.exe"
cscript //nologo "%SCRIPT_DIR%download.vbs" "%download_url%" "%DEST%"
if errorlevel 1 (echo Download failed. & goto :eof)

start /wait "" "%DEST%" %install_args%
echo Done.
goto :eof

:set_compat_flag
set /p exepath=Full path to the executable to apply the compat flag to:
echo Set compatibility flags for:
echo   %exepath%
echo To:
echo   %layer_value%
set /p confirm=Proceed? [y/N]:
if /i not "%confirm%"=="y" (echo Skipped. & goto :eof)

reg add "HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" /v "%exepath%" /t REG_SZ /d "%layer_value%" /f
echo Done.
goto :eof

:reinstall_driver
echo Driver fix notes:
echo   %notes%
echo.
echo NOTE: Windows XP does not use bcdedit/test-signing mode ^(that is a
echo Vista+/Win7 mechanism^). On XP, driver-signature enforcement is controlled
echo under Control Panel -^> System -^> Hardware -^> Driver Signing, where you can
echo set it to "Ignore" temporarily for an unsigned/legacy vendor driver, then
echo set it back to "Warn" or "Block" afterward.
set /p confirm=Confirm you understand this before continuing manually? [y/N]:
if /i not "%confirm%"=="y" (echo Skipped. & goto :eof)

echo Run the driver installer manually, then re-run diagnose.vbs to confirm the fix.
goto :eof

:refetch_installer
echo Re-download installer for %entry_name% from:
echo   %entry_download_url%
set /p confirm=Proceed? [y/N]:
if /i not "%confirm%"=="y" (echo Skipped. & goto :eof)

set "DEST=%TEMP%\legacyfix_reinstall.exe"
cscript //nologo "%SCRIPT_DIR%download.vbs" "%entry_download_url%" "%DEST%"
echo Downloaded to %DEST%
goto :eof

:use_alternative
echo.
echo Suggested alternative ^(name^|homepage_url^):
cscript //nologo "%SCRIPT_DIR%lookup_entry.vbs" "%alternative_id%"
goto :eof
