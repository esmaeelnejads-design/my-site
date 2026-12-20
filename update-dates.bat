@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"

echo Step 1/3: saving your changes...
git add .
git commit -m "update price lists"

echo.
echo Step 2/3: updating the dates of the price lists...
> dates.json echo {
set "FIRST=1"
for %%f in (files\*.pdf) do (
  set "ISO="
  for /f %%d in ('git log -1 --format^=%%cs -- "files/%%~nxf"') do set "ISO=%%d"
  if not defined ISO set "ISO=2026-01-01"
  if defined FIRST (set "SEP= ") else (set "SEP=,")
  set "FIRST="
  >> dates.json echo !SEP! "files/%%~nxf": "!ISO!"
  echo %%~nxf   !ISO!
)
>> dates.json echo }

echo.
echo Step 3/3: publishing to the site...
git add dates.json
git commit -m "update dates"
git push

echo.
echo Finished. Wait 1-3 minutes, then refresh the site with Ctrl+Shift+R.
pause
