@echo off
cd /d "%~dp0"
where node >nul 2>nul || (echo Cai Node.js 22 truoc. & pause & exit /b 1)
node scripts\build.mjs || (pause & exit /b 1)
start "TinEdu Studio" cmd /k node server\local.mjs studio
start "" http://127.0.0.1:4780
