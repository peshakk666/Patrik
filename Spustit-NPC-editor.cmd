@echo off
setlocal
cd /d "%~dp0"
set "ENGINE=%~1"
if not defined ENGINE for %%G in (godot.exe godot4.exe) do if not "%%~$PATH:G"=="" set "ENGINE=%%~$PATH:G"
if not defined ENGINE for /f "delims=" %%G in ('powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $d=New-Object Windows.Forms.OpenFileDialog; $d.Title='Vyberte Godot 4.7.2 Standard'; $d.Filter='Godot (*.exe)|*.exe'; if ($d.ShowDialog() -eq 'OK') { $d.FileName }"') do set "ENGINE=%%G"
if not defined ENGINE exit /b 1
"%ENGINE%" --headless --editor --path "%~dp0game" --import
if errorlevel 1 goto chyba
"%ENGINE%" --single-window --path "%~dp0game" -- --open-npc-editor
if not errorlevel 1 exit /b 0
:chyba
echo Spusteni se nezdarilo. Zkontrolujte verzi a cestu k souboru Godot.
pause
exit /b 1
