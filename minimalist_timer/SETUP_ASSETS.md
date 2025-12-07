# Setup Assets (Logo & Sound)

## Required Files

You need to add these files before building the app:

### 1. Timer End Sound

**Location**: `assets/sounds/timer_end.wav`

Place your timer completion sound file here. The app will play this when the timer finishes.

### 2. App Logo

**Location**: `assets/logo/minimalist_timer_logo.png`

Place your app logo here (recommended size: 1024x1024 px).

## Setting Up the App Icon

After adding your logo to `assets/logo/minimalist_timer_logo.png`, you need to generate the Android launcher icons:

### Option 1: Using flutter_launcher_icons (Recommended)

1. Add to `pubspec.yaml` under `dev_dependencies`:

   ```yaml
   flutter_launcher_icons: ^0.13.1
   ```

2. Add configuration at the end of `pubspec.yaml`:

   ```yaml
   flutter_launcher_icons:
     android: true
     ios: false
     image_path: "assets/logo/minimalist_timer_logo.png"
     adaptive_icon_background: "#FFFFFF"
     adaptive_icon_foreground: "assets/logo/minimalist_timer_logo.png"
   ```

3. Run:
   ```bash
   flutter pub get
   flutter pub run flutter_launcher_icons
   ```

### Option 2: Manual Icon Generation

1. Use an online tool like:

   - https://icon.kitchen/
   - https://appicon.co/
   - https://easyappicon.com/

2. Upload your logo and download the Android icon pack

3. Replace the icons in:
   - `android/app/src/main/res/mipmap-hdpi/ic_launcher.png`
   - `android/app/src/main/res/mipmap-mdpi/ic_launcher.png`
   - `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png`
   - `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png`
   - `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png`

## Quick Setup

1. Create the directories:

   ```bash
   mkdir assets\sounds
   mkdir assets\logo
   ```

2. Add your files:

   - Copy `timer_end.wav` to `assets/sounds/`
   - Copy `minimalist_timer_logo.png` to `assets/logo/`

3. Generate icons (if using Option 1 above)

4. Rebuild the app:
   ```bash
   flutter build apk --release
   ```

## Testing Without Assets

The app will work without these files, but:

- No sound will play when timer ends (error in debug console only)
- Default Flutter icon will be used

## Notes

- Sound file must be WAV format
- Logo should be PNG with transparent background (recommended)
- Logo should be square (1:1 aspect ratio)
