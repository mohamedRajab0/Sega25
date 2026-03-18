# Game Sound Effects Guide

## Required Sound Files

Place the following MP3 sound files in `assets/sounds/`:

### Core Game Sounds
- **place.mp3** - Played when a piece is placed on the board (soft, clean sound)
- **move.mp3** - Played when a piece moves to an empty cell (slide/whoosh sound)
- **capture.mp3** - Played when opponent pieces are captured (impact sound)
- **turn.mp3** - Played when turn passes to the other player (notification beep)
- **gameover.mp3** - Played when the game ends (victory/defeat fanfare)
- **invalid.mp3** - Played for invalid moves (error beep)

## Sound Implementation Notes

1. **Sound Service** (`lib/services/sound_service.dart`):
   - Singleton pattern for audio management
   - Enable/disable sound globally with `setSoundEnabled()`
   - All sound methods have silent fallback (no crash if file missing)

2. **Integration Points**:
   - Piece placement: `GameProvider.placeAt()`
   - Piece movement: `GameProvider._applyMove()`
   - Piece capture: `GameProvider._applyMove()`
   - Game over: `GameProvider._applyMove()` & `GameProvider.ensureTurnHasMoveOrPass()`
   - Turn changes: `GameProvider.ensureTurnHasMoveOrPass()`

3. **Audio Format**:
   - Format: MP3 or WAV (MP3 recommended for web/mobile)
   - Duration: 200-500ms per sound (keep them snappy)
   - Sample rate: 44100 Hz or higher
   - Mono or Stereo

## Testing Without Sound Files

The app works without sound files - they're optional. If files are missing, the app silently skips playback.

To test sound functionality:
1. Add dummy sound files to `assets/sounds/`
2. Or download royalty-free game sound effects from sites like:
   - freesound.org
   - opengameart.org
   - zapsplat.com
