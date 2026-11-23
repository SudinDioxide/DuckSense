@echo off
echo ========================================================
echo       DuskSense - One-Click Vercel Deployment
echo ========================================================
echo.

cd /d "c:\Users\hasur\OneDrive\Desktop\FYP\PROJECT\dusksense_app"

echo [1/3] Building latest Flutter Web production assets...
call "C:\Users\hasur\Downloads\flutter\bin\flutter.bat" build web
if %errorlevel% neq 0 (
    echo [-] Flutter web build failed! Check errors above.
    pause
    exit /b %errorlevel%
)

echo.
echo [2/3] Checking Vercel login status...
call npx vercel whoami >nul 2>&1
if %errorlevel% neq 0 (
    echo [*] Please log in to your Vercel account in the browser/CLI...
    call npx vercel login
)

echo.
echo [3/3] Deploying to Vercel Production...
call npx vercel --prod --yes

echo.
echo ========================================================
echo       Deployment Complete! Check live URL above.
echo ========================================================
pause
