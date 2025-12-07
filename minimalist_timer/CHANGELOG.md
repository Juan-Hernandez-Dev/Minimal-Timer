# Changelog

## Version 2.0.0 - Pomodoro Update

### ✨ New Features

#### Tab Navigation

- Added tab system to switch between Timer and Pomodoro modes
- Clean, minimal tab interface at the top of the screen

#### Pomodoro Mode

- **Automatic Pomodoro Cycle**: 25 min work → 10 sec warning → 5 min break
- **Phase Indicators**: Color-coded visual feedback (Red/Orange/Green)
- **Pomodoro Counter**: Tracks completed work sessions
- **10-Second Warning**: Notification before break starts with dialog
- **Auto-Cycling**: Seamlessly transitions between work and break
- **Enhanced Volume Control**:
  - Saves current notification volume
  - Mutes notifications to 0 during Pomodoro
  - Restores original volume when finished

#### Landscape Support

- **Fixed**: Start button now visible in landscape mode
- Responsive layout adapts to orientation
- Optimized spacing and font sizes for horizontal view
- Scrollable content prevents UI cutoff

### 🔧 Improvements

#### Code Quality

- Replaced deprecated `withOpacity()` with `withValues(alpha:)`
- Replaced deprecated `activeColor` with `activeTrackColor`
- Better code organization with separate Timer and Pomodoro screens

#### UI/UX

- Consistent button styling across all screens
- Better spacing in landscape mode
- Improved readability with adjusted font sizes
- SingleChildScrollView with ConstrainedBox for reliable layouts

### 🛠️ Technical Changes

#### Android Native Code

- Added `VOLUME_CHANNEL` for notification volume control
- New methods: `getNotificationVolume()` and `setNotificationVolume()`
- Volume clamping to prevent invalid values
- Silent volume changes (no UI feedback)

#### Flutter Code

- New `MainScreen` with TabController
- Separate `TimerScreen` and `PomodoroScreen` widgets
- `PomodoroPhase` enum for state management
- Enhanced state management for Pomodoro cycles

### 📱 Platform Support

- Android: Full support with volume control
- iOS/Web/Desktop: Timer mode works, Pomodoro volume control may need platform-specific implementation

### 🎯 Focus Enhancements

- **Simple Timer**: DND mode blocks notifications
- **Pomodoro**: Aggressive mode mutes notification volume completely
- Both modes restore settings when finished or cancelled

---

## Version 1.0.0 - Initial Release

- Simple timer with iOS-style pickers
- Do Not Disturb mode
- Sound notifications
- Minimalist black and white design
- Custom app icon
