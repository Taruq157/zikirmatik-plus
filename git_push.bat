@echo off
set msg=%*
if "%msg%"=="" set msg=Update Zikirmatik Plus

git add .
git commit -m "%msg%"
git push origin main
echo [OK] Degisiklikler GitHub'a basariyla gonderildi!
