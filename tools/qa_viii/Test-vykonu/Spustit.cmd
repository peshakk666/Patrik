@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "APP=%~dp0.."
if exist "%~dp0Patrik.pck" set "APP=%~dp0."
if not "%~1"=="" set "APP=%~dp1."
if not exist "%APP%\Patrik.exe" goto missing
if not exist "%APP%\Patrik.pck" goto missing
echo PATRIK VIII   /   TEST 1920 x 1080
echo Zavrete hru a dalsi narocne aplikace. Potrebujete 350 MB volneho mista.
echo 1  Nizka kvalita
echo 2  Stredni kvalita
echo 3  Naklady jabloni ve verzi 9.0.0 na nizke kvalite
choice /c 123 /n /m "Volba 1, 2 nebo 3: "
if errorlevel 4 exit /b 1
if not errorlevel 1 exit /b 1
set "MODE=%ERRORLEVEL%"
set "BENCH_QUALITY=0"
set "BENCH_DIAG=no"
set "BENCH_FRAMES=30"
if "%MODE%"=="2" set "BENCH_QUALITY=1"
if "%MODE%"=="3" set "BENCH_DIAG=yes"
set "VI_ISOLATED=yes"
set "BENCH_PROFILE=Patrik_Bench_811_%RANDOM%_%RANDOM%"
set "RUN=%TEMP%\%BENCH_PROFILE%"
set "DEST=%~dp0Vysledky-%BENCH_PROFILE%"
if exist "%RUN%" goto failed
if exist "%DEST%" goto failed
mkdir "%RUN%" || goto failed
mkdir "%DEST%" || goto failed
copy /b "%APP%\Patrik.exe" "%RUN%\Patrik.exe" >nul || goto failed
copy /b "%APP%\Patrik.pck" "%RUN%\Patrik.pck" >nul || goto failed
copy /b "%~dp0mereni.gd" "%RUN%\mereni.gd" >nul || goto failed
> "%RUN%\override.cfg" echo [application]
>>"%RUN%\override.cfg" echo config/name="%BENCH_PROFILE%"
>>"%RUN%\override.cfg" echo config/use_custom_user_dir=true
>>"%RUN%\override.cfg" echo config/custom_user_dir_name="%BENCH_PROFILE%"
if not exist "%RUN%\override.cfg" goto failed
pushd "%RUN%" || goto failed
echo Bezi mereni. Neovladejte hru. Po dokonceni se sama zavre.
start "" /wait "%RUN%\Patrik.exe" --resolution 1920x1080 --position 0,0 --disable-vsync --audio-driver Dummy --rendering-method gl_compatibility --log-file "%DEST%\godot.log" --script "%RUN%\mereni.gd"
set "STATUS=%ERRORLEVEL%"
popd
del /q "%RUN%\Patrik.exe" "%RUN%\Patrik.pck" "%RUN%\mereni.gd" "%RUN%\override.cfg"
rmdir "%RUN%" 2>nul
if not "%STATUS%"=="0" goto failed
if not exist "%DEST%\hotovo.txt" goto failed
echo Hotovo. Vysledky jsou v souboru mereni.csv
echo "%DEST%"
pause
exit /b 0
:missing
echo Rozbalte adresar Test-vykonu vedle Patrik.exe a Patrik.pck.
echo Muzete take pretahnout Patrik.exe na Spustit.cmd.
pause
exit /b 2
:failed
echo Test nebyl dokoncen. Zkontrolujte slozku Vysledky a soubor godot.log.
pause
exit /b 3
