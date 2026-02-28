#requires -version 5.1
<#
  Windows 12 Shell (Safe Ultra Demo)
  - Multi-file shell assets (HTML/CSS/JS/JSON)
  - Optional auto-start at sign-in (Startup shortcut)
  - Optional 10-minute BAT trigger in user-space
  - No shell hijacking, no policy lockouts, no Task Manager blocking
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceShellRoot = Join-Path $scriptRoot 'shell'

$installRoot = Join-Path $env:LOCALAPPDATA 'Win12Shell'
$appRoot = Join-Path $installRoot 'app'
$assetsRoot = Join-Path $appRoot 'assets'

$htmlPath = Join-Path $appRoot 'index.html'
$cssPath = Join-Path $assetsRoot 'styles.css'
$jsPath = Join-Path $assetsRoot 'app.js'
$jsonPath = Join-Path $assetsRoot 'apps.json'
$launcherPath = Join-Path $appRoot 'Launch-Win12Shell.ps1'
$batPath = Join-Path $appRoot 'Win12_After10Min.bat'

$desktopShortcut = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Windows 12 Shell.lnk'
$startMenuDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Windows 12 Shell'
$startMenuShortcut = Join-Path $startMenuDir 'Windows 12 Shell.lnk'
$startupShortcut = Join-Path ([Environment]::GetFolderPath('Startup')) 'Windows 12 Shell.lnk'

function New-LauncherScript {
@'
param()
$ErrorActionPreference = 'SilentlyContinue'

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$indexPath = Join-Path $scriptDir 'index.html'
$batPath = Join-Path $scriptDir 'Win12_After10Min.bat'

Start-Job -ScriptBlock {
  param($p)
  Start-Sleep -Seconds 600
  if (Test-Path $p) { Start-Process -FilePath $p -WindowStyle Normal }
} -ArgumentList $batPath | Out-Null

$edgeCandidates = @(
  "$env:ProgramFiles (x86)\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
)
$edge = $edgeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
$fileUrl = 'file:///' + ($indexPath -replace '\\','/')

if ($edge) {
  Start-Process -FilePath $edge -ArgumentList "--app=$fileUrl --start-fullscreen"
} else {
  Start-Process -FilePath $indexPath
}
'@
}

function New-After10MinBat {
@'
@echo off
title Win12 Timed Action
echo =========================================
echo   Windows 12 Shell Demo - Timed Action
echo =========================================
echo This BAT started after 10 minutes of shell usage.
echo You can edit this file: Win12_After10Min.bat
pause
'@
}

function New-Shortcut {
  param(
    [Parameter(Mandatory)] [string]$Path,
    [Parameter(Mandatory)] [string]$TargetPath,
    [string]$Arguments = '',
    [string]$WorkingDirectory = '',
    [string]$Description = 'Windows 12 Shell Demo'
  )

  $wsh = New-Object -ComObject WScript.Shell
  $s = $wsh.CreateShortcut($Path)
  $s.TargetPath = $TargetPath
  if ($Arguments) { $s.Arguments = $Arguments }
  if ($WorkingDirectory) { $s.WorkingDirectory = $WorkingDirectory }
  $s.Description = $Description
  $s.IconLocation = "$env:SystemRoot\System32\shell32.dll,220"
  $s.Save()
}

$form = New-Object Windows.Forms.Form
$form.Text = 'Windows 12 Shell Installer (Safe Ultra Demo)'
$form.Size = New-Object Drawing.Size(700, 470)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.BackColor = [Drawing.Color]::FromArgb(16, 26, 45)
$form.ForeColor = [Drawing.Color]::White

$title = New-Object Windows.Forms.Label
$title.Text = 'Установка Windows 12 Shell — Ultra Demo'
$title.Font = New-Object Drawing.Font('Segoe UI', 16, [Drawing.FontStyle]::Bold)
$title.Location = New-Object Drawing.Point(24, 16)
$title.Size = New-Object Drawing.Size(650, 34)

$desc = New-Object Windows.Forms.Label
$desc.Text = 'Большая модульная оболочка: lock screen, desktop, explorer, store, quick settings, notifications.'
$desc.Location = New-Object Drawing.Point(24, 52)
$desc.Size = New-Object Drawing.Size(650, 36)

$log = New-Object Windows.Forms.TextBox
$log.Location = New-Object Drawing.Point(24, 94)
$log.Size = New-Object Drawing.Size(650, 142)
$log.Multiline = $true
$log.ReadOnly = $true
$log.BackColor = [Drawing.Color]::FromArgb(11, 20, 36)
$log.ForeColor = [Drawing.Color]::FromArgb(175, 210, 255)
$log.Text = "• Папка установки: $installRoot`r`n• Будут скопированы отдельные файлы: index.html + assets\styles.css + assets\app.js + assets\apps.json`r`n• Ярлыки: Desktop + Start Menu`r`n• Опции: автозапуск и таймер Win12_After10Min.bat`r`n• Безопасность: не блокирует диспетчер задач, не меняет Winlogon, не трогает политики."

$chkStartup = New-Object Windows.Forms.CheckBox
$chkStartup.Text = 'Запускать оболочку автоматически после входа в Windows'
$chkStartup.Location = New-Object Drawing.Point(24, 248)
$chkStartup.Size = New-Object Drawing.Size(650, 24)
$chkStartup.Checked = $true

$chkBat = New-Object Windows.Forms.CheckBox
$chkBat.Text = 'Включить запуск Win12_After10Min.bat через 10 минут'
$chkBat.Location = New-Object Drawing.Point(24, 274)
$chkBat.Size = New-Object Drawing.Size(650, 24)
$chkBat.Checked = $true

$chkLaunch = New-Object Windows.Forms.CheckBox
$chkLaunch.Text = 'Запустить оболочку сразу после установки'
$chkLaunch.Location = New-Object Drawing.Point(24, 300)
$chkLaunch.Size = New-Object Drawing.Size(650, 24)
$chkLaunch.Checked = $true

$progress = New-Object Windows.Forms.ProgressBar
$progress.Location = New-Object Drawing.Point(24, 334)
$progress.Size = New-Object Drawing.Size(650, 20)

$status = New-Object Windows.Forms.Label
$status.Text = 'Готово к установке.'
$status.Location = New-Object Drawing.Point(24, 360)
$status.Size = New-Object Drawing.Size(650, 24)

$btnInstall = New-Object Windows.Forms.Button
$btnInstall.Text = 'Install'
$btnInstall.Location = New-Object Drawing.Point(482, 396)
$btnInstall.Size = New-Object Drawing.Size(92, 34)

$btnCancel = New-Object Windows.Forms.Button
$btnCancel.Text = 'Cancel'
$btnCancel.Location = New-Object Drawing.Point(582, 396)
$btnCancel.Size = New-Object Drawing.Size(92, 34)

$form.Controls.AddRange(@($title,$desc,$log,$chkStartup,$chkBat,$chkLaunch,$progress,$status,$btnInstall,$btnCancel))
$btnCancel.Add_Click({ $form.Close() })

$btnInstall.Add_Click({
  try {
    $btnInstall.Enabled = $false
    $status.Text = 'Создаём папки...'; $progress.Value = 12
    New-Item -ItemType Directory -Force -Path $assetsRoot | Out-Null

    if (-not (Test-Path $sourceShellRoot)) {
      throw "Не найдена папка shell рядом с Windows12_Setup.ps1"
    }

    $status.Text = 'Копируем оболочку (много файлов)...'; $progress.Value = 38
    Copy-Item -Path (Join-Path $sourceShellRoot 'index.html') -Destination $htmlPath -Force
    Copy-Item -Path (Join-Path $sourceShellRoot 'assets\styles.css') -Destination $cssPath -Force
    Copy-Item -Path (Join-Path $sourceShellRoot 'assets\app.js') -Destination $jsPath -Force
    Copy-Item -Path (Join-Path $sourceShellRoot 'assets\apps.json') -Destination $jsonPath -Force

    $status.Text = 'Пишем лаунчер...'; $progress.Value = 58
    Set-Content -Path $launcherPath -Value (New-LauncherScript) -Encoding UTF8

    if ($chkBat.Checked) {
      $status.Text = 'Пишем BAT для таймера...'; $progress.Value = 70
      Set-Content -Path $batPath -Value (New-After10MinBat) -Encoding ASCII
    } elseif (Test-Path $batPath) {
      Remove-Item -Path $batPath -Force
    }

    $status.Text = 'Создаём ярлыки...'; $progress.Value = 84
    New-Item -ItemType Directory -Force -Path $startMenuDir | Out-Null
    $psExe = Join-Path $PSHOME 'powershell.exe'
    if (-not (Test-Path $psExe)) { $psExe = 'powershell.exe' }
    $args = "-NoProfile -ExecutionPolicy Bypass -File `"$launcherPath`""
    New-Shortcut -Path $desktopShortcut -TargetPath $psExe -Arguments $args -WorkingDirectory $appRoot
    New-Shortcut -Path $startMenuShortcut -TargetPath $psExe -Arguments $args -WorkingDirectory $appRoot

    if ($chkStartup.Checked) {
      New-Shortcut -Path $startupShortcut -TargetPath $psExe -Arguments $args -WorkingDirectory $appRoot -Description 'Windows 12 Shell autostart'
    } elseif (Test-Path $startupShortcut) {
      Remove-Item -Path $startupShortcut -Force
    }

    $status.Text = 'Финиш...'; $progress.Value = 100
    if ($chkLaunch.Checked) {
      Start-Process -FilePath $psExe -ArgumentList $args -WorkingDirectory $appRoot
    }

    [Windows.Forms.MessageBox]::Show(
      'Готово! Установлена модульная оболочка с отдельными файлами. BAT: Win12_After10Min.bat',
      'Установка завершена',
      'OK',
      'Information'
    ) | Out-Null

    $form.Close()
  }
  catch {
    [Windows.Forms.MessageBox]::Show("Ошибка установки:`r`n$($_.Exception.Message)", 'Ошибка', 'OK', 'Error') | Out-Null
    $btnInstall.Enabled = $true
    $status.Text = 'Ошибка.'
  }
})

[void]$form.ShowDialog()
