@echo off
set /p projPath="Inserisci il percorso della cartella del progetto: "
REM Usa percorso relativo allo stesso folder del .bat
set scriptPath=%~dp0ProjectTree.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%scriptPath%" "%projPath%"
pause
