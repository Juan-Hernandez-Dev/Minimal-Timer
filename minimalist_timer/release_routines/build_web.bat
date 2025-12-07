@echo off
echo ========================================
echo Building Web App
echo ========================================
echo.

cd ..

echo Cleaning previous builds...
call flutter clean
echo.

echo Getting dependencies...
call flutter pub get
echo.

echo Building Web (release)...
call flutter build web --release
echo.

echo ========================================
echo Build Complete!
echo ========================================
echo Web files location: build\web\
echo.
echo To test locally, run: flutter run -d chrome
echo To deploy, upload the build\web\ folder to your hosting service
echo.
pause
