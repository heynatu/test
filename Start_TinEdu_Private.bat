@echo off
cd /d "%~dp0"
set OLLAMA_NO_CLOUD=1
where node >nul 2>nul || (echo Cai Node.js 22 truoc. & pause & exit /b 1)
node scripts\build.mjs || (pause & exit /b 1)
start "TinEdu Private" cmd /k node server\local.mjs private
start "" http://127.0.0.1:4781
 echo Chi cham bai sau khi Ollama local da duoc cau hinh khong cloud va ngat mang/chan outbound.
