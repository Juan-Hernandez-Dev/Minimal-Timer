@echo off
echo ========================================
echo Building Windows Desktop App
echo ========================================
echo.

cd ..

echo Cleaning previous builds...
call flutter clean
echo.

echo Getting dependencies...
call flutter pub get
echo.

echo Building Windows (release)...
call flutter build windows --release
echo.

echo ========================================
echo Build Complete!
echo ========================================
echo Executable location: build\windows\x64\runner\Release\
echo.
echo You can now run: build\windows\x64\runner\Release\minimalist_timer.exe
echo.
pause
