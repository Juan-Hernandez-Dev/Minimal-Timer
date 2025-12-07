# Fix Emulator Window Position

If the Android emulator window appears at the top of your screen and you can't reach the move controls, here are several solutions:

## Quick Fix #1: Windows Keyboard Shortcut (Easiest!)

1. Click on the emulator window to make it active
2. Press `Alt + Space` to open the window menu
3. Press `M` for Move
4. Use arrow keys to move the window down
5. Press `Enter` when done

## Quick Fix #2: Windows Snap

1. Click on the emulator window
2. Press `Windows Key + Down Arrow` to snap it down
3. Or press `Windows Key + Left/Right Arrow` to snap to sides

## Quick Fix #3: Use the PowerShell Script

Run this command from the minimalist_timer folder:

```bash
powershell -ExecutionPolicy Bypass -File move_emulator.ps1
```

## Quick Fix #4: Maximize/Restore

1. Click on the emulator window
2. Press `Windows Key + Up Arrow` to maximize
3. Press `Windows Key + Down Arrow` to restore (this often resets position)

## Quick Fix #5: Task Manager

1. Open Task Manager (Ctrl + Shift + Esc)
2. Find "qemu-system-x86_64.exe" or emulator process
3. Right-click → Minimize
4. Click on taskbar to restore (often appears in better position)

## Permanent Fix: Emulator Settings

You can configure the emulator to start in a specific position:

1. Close the emulator
2. Edit: `%USERPROFILE%\.android\avd\Medium_Phone_API_36.1.avd\config.ini`
3. Add or modify these lines:
   ```
   window.x=100
   window.y=100
   ```
4. Save and restart emulator

## Alternative: Use a Different Emulator Size

Create a smaller emulator that fits better:

```bash
flutter emulators --create --name small_phone
```

Then configure it in Android Studio's AVD Manager with a smaller screen size.
