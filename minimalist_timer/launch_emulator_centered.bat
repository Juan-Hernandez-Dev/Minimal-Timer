@echo off
echo ========================================
echo Launching Android Emulator (Centered)
echo ========================================
echo.

echo Starting emulator...
start "Android Emulator" flutter emulators --launch Medium_Phone_API_36.1

echo Waiting for emulator window to appear (15 seconds)...
timeout /t 15 /nobreak >nul

echo Attempting to center emulator window...
powershell -ExecutionPolicy Bypass -File center_emulator_simple.ps1

echo.
echo If the window is still not centered, wait a few more seconds and run:
echo   powershell -ExecutionPolicy Bypass -File center_emulator_simple.ps1
echo.
pause
