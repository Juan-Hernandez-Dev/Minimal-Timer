@echo off
echo ========================================
echo Starting Minimalist Timer on Android
echo ========================================
echo.

echo Checking for running devices...
flutter devices
echo.

echo Starting emulator if needed...
start /B flutter emulators --launch Medium_Phone_API_36.1
echo Waiting for emulator to start (30 seconds)...
timeout /t 30 /nobreak
echo.

echo Running app on Android...
flutter run -d android
