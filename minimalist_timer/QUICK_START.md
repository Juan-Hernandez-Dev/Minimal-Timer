# Quick Start Guide

## Setup Sound File (Important!)

Before running, you need to add a sound file:

1. Place a file named `timer_end.wav` in the `sounds/` folder
2. See `SOUND_SETUP.md` for detailed instructions on getting/creating the sound

**Note**: The app will run without the sound file, but won't play audio when timer ends.

## Running on Android Emulator

### Method 1: Using the batch file (Easiest)

```bash
run_android.bat
```

### Method 2: Manual steps

1. Start the emulator:

   ```bash
   flutter emulators --launch Medium_Phone_API_36.1
   ```

2. Wait for emulator to fully boot (30-60 seconds)

3. Run the app:
   ```bash
   flutter run -d android
   ```

## Running on Other Platforms

### Windows Desktop

```bash
flutter run -d windows
```

### Web Browser

```bash
flutter run -d chrome
```

### Check Available Devices

```bash
flutter devices
```

## Hot Reload

While the app is running, you can:

- Press `r` to hot reload
- Press `R` to hot restart
- Press `q` to quit

## Troubleshooting

### Emulator not showing up?

- Wait longer (emulators can take 1-2 minutes to start)
- Check if emulator window opened
- Run `flutter devices` to verify it's detected

### Sound not playing?

- Make sure `sounds/timer_end.wav` exists
- Check the debug console for error messages
- Verify the file is a valid WAV format
