# Release Routines

Batch files for building and releasing the Minimalist Timer app on different platforms.

## Available Scripts

### Windows-Compatible Builds

- **build_android.bat** - Build Android APK and App Bundle
- **build_windows.bat** - Build Windows desktop executable
- **build_web.bat** - Build web application
- **build_all_windows.bat** - Build all Windows-compatible platforms at once

### Platform-Specific Builds (Require specific OS)

- **build_ios.bat** - iOS build instructions (requires macOS + Xcode)
- **build_macos.bat** - macOS build instructions (requires macOS + Xcode)
- **build_linux.bat** - Linux build instructions (requires Linux)

## Usage

Simply double-click the desired batch file or run from command prompt:

```cmd
cd release_routines
build_android.bat
```

## Build Outputs

### Android

- APK: `build\app\outputs\flutter-apk\app-release.apk`
- App Bundle: `build\app\outputs\bundle\release\app-release.aab`

### Windows

- Executable: `build\windows\x64\runner\Release\minimalist_timer.exe`

### Web

- Files: `build\web\` (upload entire folder to hosting)

### iOS (macOS only)

- Archive via Xcode after running build script

### macOS (macOS only)

- App: `build\macos\Build\Products\Release\minimalist_timer.app`

### Linux (Linux only)

- Bundle: `build\linux\x64\release\bundle\`

## Prerequisites

- Flutter SDK installed and in PATH
- For Android: Android SDK and tools configured
- For iOS/macOS: macOS with Xcode installed
- For Linux: Linux environment with required dependencies

## Notes

- All scripts clean previous builds before starting
- Scripts automatically fetch dependencies
- iOS and macOS builds require code signing for distribution
- Android App Bundle (.aab) is required for Google Play Store
- APK (.apk) can be distributed directly or via other stores
