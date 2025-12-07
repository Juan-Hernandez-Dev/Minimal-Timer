@echo off
echo ========================================
echo Building All Platforms (Windows-compatible)
echo ========================================
echo.
echo This will build:
echo - Android (APK and App Bundle)
echo - Windows Desktop
echo - Web
echo.
echo Press any key to continue or Ctrl+C to cancel...
pause >nul
echo.

call build_android.bat
echo.

call build_windows.bat
echo.

call build_web.bat
echo.

echo ========================================
echo All Builds Complete!
echo ========================================
echo.
pause
