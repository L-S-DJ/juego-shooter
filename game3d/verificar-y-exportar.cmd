@echo off
REM v0.4a5 · importa, prueba 10 s sin ventana (menú y partida) y exporta a build\v0.4a5.exe
REM Se usa el ejecutable _console para que los errores se vean en esta ventana.
set GODOT=C:\Users\lykcu\Godot\Godot_v4.7.2-stable_win64_console.exe
cd /d "%~dp0"
echo [1/4] Importando recursos...
"%GODOT%" --headless --path . --import
echo [2/4] Prueba del menu (revise SCRIPT ERROR / Parse Error abajo)...
"%GODOT%" --headless --path . --quit-after 300
echo [3/4] Prueba de la partida 10 s...
"%GODOT%" --headless --path . res://scenes/main.tscn --quit-after 600
echo [4/4] Exportando a ..\build\v0.4a5.exe ...
"%GODOT%" --headless --path . --export-release "Windows Desktop" ..\build\v0.4a5.exe
echo Listo.
pause
