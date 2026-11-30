@echo off
cd /d "%~dp0"
where node >nul 2>nul || (echo Cai Node.js 22.x truoc. & pause & exit /b 1)
call npm ci --ignore-scripts --no-audit --no-fund || (pause & exit /b 1)
call npm run lint || (pause & exit /b 1)
call npm test || (pause & exit /b 1)
call npm run verify:vercel || (pause & exit /b 1)
echo Vercel local preflight OK. Chua deploy live.
pause
