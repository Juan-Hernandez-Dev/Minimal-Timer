# Sound Setup Instructions

The app needs a `timer_end.wav` file to play when the timer completes.

## Quick Setup Options

### Option 1: Generate a Simple Beep (Requires Python)

1. Install required packages:

   ```bash
   pip install numpy scipy
   ```

2. Run the generator:
   ```bash
   cd sounds
   python generate_sound.py
   ```

### Option 2: Download a Free Sound

1. Visit one of these sites:

   - [Freesound.org](https://freesound.org)
   - [Zapsplat.com](https://zapsplat.com)
   - [Mixkit.co](https://mixkit.co)

2. Search for "timer" or "bell" or "ding"

3. Download a WAV file

4. Rename it to `timer_end.wav`

5. Place it in the `sounds/` folder

### Option 3: Use Your Own Sound

1. Record or create your own sound file

2. Convert it to WAV format (if needed)

3. Name it `timer_end.wav`

4. Place it in the `sounds/` folder

## Testing Without Sound

The app will work without the sound file - it will just show an error in the debug console when the timer ends. The completion dialog will still appear.

## Recommended Sound Characteristics

- **Duration**: 1-3 seconds
- **Format**: WAV (uncompressed)
- **Sample Rate**: 44.1kHz or 48kHz
- **Style**: Pleasant, not jarring (like iOS timer sounds)
