@echo off
cd /d "%~dp0"
echo Step 1/2: updating dates of price lists...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0update-dates.ps1"
if errorlevel 1 (
  echo.
  echo ERROR: something went wrong. Take a screenshot and send it.
  pause
  exit /b 1
)
echo.
echo Step 2/2: publishing to the site...
git add .
git commit -m "update price lists"
git push
echo.
echo Finished. Wait 1-3 minutes and refresh the site with Ctrl+F5.
pause
