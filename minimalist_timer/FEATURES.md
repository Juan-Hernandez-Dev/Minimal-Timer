# Minimalist Timer - Features

## Latest Build

**Location**: `build/app/outputs/flutter-apk/app-release.apk`

## Core Features

### 1. Ultra-Minimalist Design

- Pure black background
- Large white numbers (80pt)
- No distractions, minimal colors
- Focus on the essentials
- Responsive layout for portrait and landscape modes

### 2. Two Modes: Timer & Pomodoro

**Tab Navigation:**

- Simple tab interface to switch between Timer and Pomodoro modes
- Each mode optimized for different focus techniques

### 3. Simple Timer Mode

**Features:**

- iOS-style scrolling pickers for hours, minutes, seconds
- Do Not Disturb toggle to block notifications
- Clean white "Start" button
- Responsive design works in both portrait and landscape

**When Timer is Running:**

- Time is perfectly centered on screen
- Tap the time to pause/resume
- When paused, two buttons appear:
  - **Restart**: Resets timer to original duration and resumes
  - **Cancel**: Stops timer and returns to setup screen

### 4. Pomodoro Mode (NEW!)

**Automatic Pomodoro Cycle:**

- 25 minutes work session
- 10 seconds warning before break
- 5 minutes break time
- Automatic cycling between work and break
- Visual indicators for each phase (color-coded)
- Pomodoro counter to track completed sessions

**Enhanced Focus Mode:**

- Saves current notification volume
- Mutes notification volume to 0 during Pomodoro
- Automatically restores volume when Pomodoro ends or is cancelled
- More aggressive than simple timer's DND mode

**Phase Indicators:**

- 🔴 Red: Work Session (25 min)
- 🟠 Orange: Break Starting (10 sec warning)
- 🟢 Green: Break Time (5 min)

**How Pomodoro Works:**

1. Start Pomodoro → 25 min work session begins
2. Work session ends → Sound plays + "Starting break in 10 seconds" dialog
3. 10 second countdown → Gives you time to prepare for break
4. Break begins → 5 min break session
5. Break ends → Sound plays + "Starting work session" dialog
6. Cycle repeats automatically

### 5. Sound Notifications

- Plays custom sound when timer/phase completes
- Sound file: `assets/sounds/timer_end.wav`
- Alerts you at phase transitions in Pomodoro mode

### 6. Custom App Icon

- Your logo from `assets/logo/minimalist_timer_logo.png`
- Adaptive icon for modern Android devices

### 7. Landscape Support (FIXED!)

- All UI elements now properly visible in landscape mode
- Start button always accessible
- Optimized spacing and sizing for horizontal orientation
- Scrollable layout prevents content cutoff

## How to Use

### Simple Timer:

1. Select "Timer" tab
2. Set your time with the pickers
3. Toggle "Block Notifications" if desired
4. Tap "Start"
5. Tap time to pause/resume
6. Use Restart/Cancel buttons when paused

### Pomodoro:

1. Select "Pomodoro" tab
2. Toggle "Mute Notifications" for enhanced focus
3. Tap "Start Pomodoro"
4. Work for 25 minutes
5. Get 10 second warning before break
6. Take 5 minute break
7. Repeat automatically
8. Tap time to pause, use Cancel to stop cycle

## Permissions

The app requests:

- **Do Not Disturb Access**: Required for Simple Timer's notification blocking
- **Audio Settings**: Required for Pomodoro's volume control
- First time you enable these features, you'll be prompted to grant permissions

## Focus Philosophy

This app is designed to help you concentrate by:

- Removing all visual distractions
- Blocking/muting notifications that break your flow
- Providing simple, intuitive controls
- Keeping the interface minimal and clean
- Automating the Pomodoro technique for optimal productivity

Perfect for:

- Pomodoro technique (automated!)
- Study sessions
- Deep work periods
- Meditation
- Any focused activity
- Time boxing tasks
