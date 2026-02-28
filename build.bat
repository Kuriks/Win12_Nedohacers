@echo off
setlocal enabledelayedexpansion

title Windows 12 Shell Demo Builder
echo =========================================
echo   Windows 12 Shell Demo - Package Build
echo =========================================
echo.

if exist dist rmdir /s /q dist
mkdir dist
mkdir dist\Windows12ShellDemo
mkdir dist\Windows12ShellDemo\shell
mkdir dist\Windows12ShellDemo\shell\assets

copy /y Windows12_Setup.ps1 dist\Windows12ShellDemo\ >nul
copy /y shell\index.html dist\Windows12ShellDemo\shell\ >nul
copy /y shell\assets\styles.css dist\Windows12ShellDemo\shell\assets\ >nul
copy /y shell\assets\app.js dist\Windows12ShellDemo\shell\assets\ >nul
copy /y shell\assets\apps.json dist\Windows12ShellDemo\shell\assets\ >nul

(
  echo Windows 12 Shell Demo ^(Safe Ultra Edition^)
  echo.
  echo Files in this package:
  echo - Windows12_Setup.ps1
  echo - shell\index.html
  echo - shell\assets\styles.css
  echo - shell\assets\app.js
  echo - shell\assets\apps.json
  echo.
  echo Install command:
  echo   powershell -ExecutionPolicy Bypass -File Windows12_Setup.ps1
  echo.
  echo Features:
  echo - Lock screen with swipe-up unlock
  echo - Modular multi-file shell assets
  echo - Desktop shell: Browser / Settings / Store / Explorer / Media / Terminal / Notes / Mail / Camera / Calendar
  echo - Quick Settings + Notifications + Widgets + Search + Command Palette panels
  echo - Theme presets + draggable app window + command palette (Ctrl+K)
  echo - Optional autostart after sign-in
  echo - Optional BAT timer action: Win12_After10Min.bat
  echo.
  echo Safety:
  echo - User-space install only
  echo - No Winlogon shell replacement
  echo - No disabling Task Manager/Registry tools
) > dist\Windows12ShellDemo\README.txt

powershell -NoProfile -Command "Compress-Archive -Path 'dist\\Windows12ShellDemo\\*' -DestinationPath 'dist\\Windows12ShellDemo.zip' -Force"

if errorlevel 1 (
  echo Build failed.
  exit /b 1
)

echo.
echo Build complete:
echo   dist\Windows12ShellDemo.zip
echo.
endlocal
