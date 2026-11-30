@echo off
setlocal
rem Yapay Zeka Atolyesi - GitHub'a otomatik gonderim
rem Bu dosya index.html ile ayni klasorde durmali.
rem Kullanim: cift tikla  ya da:  github-push.bat "commit mesaji"
cd /d "%~dp0"
set "REPO=https://github.com/enesboz-9/ai_atolyesi.git"
set "MSG=%~1"
if "%MSG%"=="" set "MSG=Site guncellemesi %date% %time%"

where git >nul 2>&1
if errorlevel 1 goto nogit
if not exist "index.html" goto noindex

if not exist ".git" git init
if not exist ".git" goto fail

rem Henuz commit yoksa dal adini main yap
git rev-parse --verify -q HEAD >nul 2>&1
if errorlevel 1 git symbolic-ref HEAD refs/heads/main

if exist ".git\rebase-merge" goto busy
if exist ".git\rebase-apply" goto busy
if exist ".git\MERGE_HEAD" goto busy

set "CUR="
for /f "delims=" %%b in ('git symbolic-ref --short HEAD 2^>nul') do set "CUR=%%b"
if not "%CUR%"=="main" goto wrongbranch

git remote get-url origin >nul 2>&1
if errorlevel 1 (git remote add origin "%REPO%") else (git remote set-url origin "%REPO%")
if errorlevel 1 goto fail

git config user.name >nul 2>&1
if errorlevel 1 goto noident
git config user.email >nul 2>&1
if errorlevel 1 goto noident

rem Yalnizca site dosyalari eklenir; klasordeki diger dosyalar gonderilmez
git add -- index.html "%~nx0"
if errorlevel 1 goto fail
if exist "video\" git add -A -- video
if errorlevel 1 goto fail

git diff --cached --quiet
if errorlevel 1 goto commit
echo Yeni degisiklik yok. Gonderilmemis commit varsa gonderilecek.
goto remote

:commit
git commit -m "%MSG%"
if errorlevel 1 goto fail

:remote
git ls-remote --exit-code --heads origin main >nul 2>&1
if errorlevel 3 goto noaccess
if errorlevel 2 goto push
if errorlevel 1 goto noaccess

git pull --rebase --autostash origin main
if errorlevel 1 goto conflict

:push
git push -u origin main
if errorlevel 1 goto fail
echo.
echo TAMAM: Gonderildi - https://github.com/enesboz-9/ai_atolyesi
goto end

:nogit
echo HATA: Git bulunamadi. https://git-scm.com/download/win adresinden kur.
goto end
:noindex
echo HATA: index.html bulunamadi. Bu dosyayi site klasorune koy.
goto end
:noident
echo HATA: Git kullanici bilgisi ayarli degil. Bir kez su komutlari calistir:
echo   git config --global user.name "Adin"
echo   git config --global user.email "github-eposta-adresin"
goto end
:wrongbranch
echo HATA: Su anki dal main degil. Once "git switch main" calistir.
goto end
:busy
echo HATA: Yarim kalmis bir merge ya da rebase var. "git status" ile kontrol et.
goto end
:noaccess
echo HATA: Repoya ulasilamadi. Internet baglantisini ve GitHub girisini kontrol et.
goto end
:conflict
git rebase --abort >nul 2>&1
echo.
echo HATA: GitHub'daki degisiklikler otomatik birlestirilemedi.
echo Hicbir sey gonderilmedi. Yukaridaki git mesajini kontrol et.
goto end
:fail
echo.
echo HATA: Islem tamamlanamadi. Yukaridaki git mesajini kontrol et.

:end
echo.
pause
endlocal
