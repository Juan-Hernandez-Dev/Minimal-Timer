@echo off
echo ========================================
echo Run Emulator and Center Window
echo ========================================
echo.

echo Step 1: Launching emulator...
start "Emulator" cmd /c "flutter emulators --launch Medium_Phone_API_36.1"

echo Step 2: Waiting 20 seconds for emulator to start...
timeout /t 20 /nobreak

echo Step 3: Centering emulator window...
powershell -ExecutionPolicy Bypass -File force_center_any_window.ps1

echo.
echo If emulator is still not centered, wait a bit more and run:
echo   powershell -ExecutionPolicy Bypass -File force_center_any_window.ps1
echo.
pause
