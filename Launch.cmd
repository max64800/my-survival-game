@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"
if not exist "project.godot" goto missing
set "engine="
if defined GODOT if exist "%GODOT%" set "engine=%GODOT%"
if not defined engine for %%A in (Godot_v4.7.2-stable_win64_console.exe Godot_v4.7.2-stable_win64.exe Godot.exe) do if exist "%%A" set "engine=%CD%\%%A"
if not defined engine for /f "delims=" %%A in ('where Godot_v4.7.2-stable_win64_console.exe 2^>nul') do set "engine=%%A"
if not defined engine for /f "delims=" %%A in ('powershell.exe -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $f=New-Object System.Windows.Forms.OpenFileDialog; $f.Title='Select Godot 4.7.2 stable for Windows'; $f.Filter='Godot executable'+[char]124+'Godot*.exe'; if($f.ShowDialog() -eq 'OK'){$f.FileName}"') do set "engine=%%A"
if not defined engine goto missing
for %%E in ("%engine%") do if exist "%%~dpnE_console.exe" set "engine=%%~dpnE_console.exe"
if not exist Logs mkdir Logs
"%engine%" --version > Logs\version.txt
for %%S in (Logs\version.txt) do if %%~zS==0 goto checkfile
findstr /b /l "4.7.2.stable" Logs\version.txt >nul || goto missing
goto verified
:checkfile
powershell.exe -NoProfile -Command "$v=(Get-Item -LiteralPath $env:engine).VersionInfo; if ($v.FileMajorPart -ne 4 -or $v.FileMinorPart -ne 7 -or $v.FileBuildPart -ne 2) {exit 1}"
if errorlevel 1 goto missing
:verified
if exist ".godot\ember-ready" goto run
echo First launch. Importing the art in this separate folder. This may take several minutes.
"%engine%" --headless --audio-driver Dummy --path . --log-file "%CD%\Logs\import.log" --import
if errorlevel 1 goto failed
if not exist ".godot\extension_list.cfg" goto failed
if not exist ".godot\global_script_class_cache.cfg" goto failed
echo ok>.godot\ember-ready
:run
if /i "%~1"=="compare" goto compare
echo Press [ to switch versions, or ] to save a matched pair.
"%engine%" --audio-driver Dummy --path . --log-file "%CD%\Logs\play.log" --windowed --resolution 1600x900 -- seed=42 layout=31 claude=ember42 "ember_shots=%CD%\Captures"
exit /b %errorlevel%
:compare
set "folder=%CD%\Comparisons\Run-%RANDOM%-%RANDOM%"
mkdir "%folder%" || goto failed
copy /y Compare.html "%folder%\Compare.html" >nul
"%engine%" --audio-driver Dummy --path . --log-file "%folder%\engine.log" --windowed --resolution 1600x900 -- seed=42 layout=31 claude=ember42 embercheck ruin=1 nowarm "shots=%folder%"
if errorlevel 1 goto failed
if not exist "%folder%\frames.csv" goto failed
start "" "%folder%\Compare.html"
exit /b 0
:missing
echo Extract the entire folder and select the official Godot 4.7.2 stable Windows x64 executable.
exit /b 1
:failed
echo See Logs or the newest Comparisons folder. This run is incomplete.
exit /b 1
