@echo off
echo ========================================
echo Building iOS App
echo ========================================
echo.
echo NOTE: iOS builds require macOS with Xcode installed.
echo This script is for reference only on Windows.
echo.

cd ..

echo Cleaning previous builds...
call flutter clean
echo.

echo Getting dependencies...
call flutter pub get
echo.

echo Building iOS (release)...
call flutter build ios --release --no-codesign
echo.

echo ========================================
echo Build Complete!
echo ========================================
echo.
echo To complete iOS build on macOS:
echo 1. Open ios/Runner.xcworkspace in Xcode
echo 2. Configure signing and capabilities
echo 3. Archive and upload to App Store Connect
echo.
pause
