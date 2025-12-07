# Installation Guide

## Your APK is Ready!

**Location**: `build/app/outputs/flutter-apk/app-release.apk` (42.8MB)

## Install on Android Device

### Method 1: Direct Transfer

1. Copy `app-release.apk` to your Android phone
2. Open the file on your phone
3. Allow installation from unknown sources if prompted
4. Install the app

### Method 2: ADB Install

```bash
adb install build\app\outputs\flutter-apk\app-release.apk
```

## Before Next Build

To add sound and custom logo:

1. **Add Timer Sound**:

   - Place `timer_end.wav` in `assets/sounds/`
   - See `SETUP_ASSETS.md` for details

2. **Add App Logo**:

   - Place `minimalist_timer_logo.png` in `assets/logo/`
   - Follow icon generation steps in `SETUP_ASSETS.md`

3. **Rebuild**:
   ```bash
   flutter build apk --release
   ```

## Current Build

This APK includes:

- ✅ iOS-style liquid glass design
- ✅ Minimalist timer interface
- ✅ Dark mode support
- ⚠️ Sound will not play (no WAV file added yet)
- ⚠️ Default Flutter icon (no custom logo yet)

## App Features

- Set timer with iOS-style pickers (hours, minutes, seconds)
- Circular progress indicator
- Play, pause, and stop controls
- Glass morphism design
- Completion alert dialog
- Sound playback (when WAV file is added)
