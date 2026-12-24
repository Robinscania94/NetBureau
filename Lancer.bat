@echo off
if not exist "%~dp0NetBureau.ps1" (
  echo NetBureau.ps1 introuvable. Faites clic droit sur le zip puis Extraire tout.
  pause
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0NetBureau.ps1"
echo.
echo Prenez une photo de cette fenetre si une erreur est affichee.
pause
