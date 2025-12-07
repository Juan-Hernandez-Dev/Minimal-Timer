@echo off
echo ========================================
echo Building Android APK and App Bundle
echo ========================================
echo.

cd ..

echo Cleaning previous builds...
call flutter clean
echo.

echo Getting dependencies...
call flutter pub get
echo.

echo Building APK (debug)...
call flutter build apk
echo.

echo Building APK (release)...
call flutter build apk --release
echo.

echo Building App Bundle (release)...
call flutter build appbundle --release
echo.

echo ========================================
echo Build Complete!
echo ========================================
echo APK location: build\app\outputs\flutter-apk\app-release.apk
echo App Bundle location: build\app\outputs\bundle\release\app-release.aab
echo.
pause
