import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  late AudioPlayer _audioPlayer;
  bool _soundEnabled = true;

  factory SoundService() {
    return _instance;
  }

  SoundService._internal() {
    _audioPlayer = AudioPlayer();
  }

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  bool get soundEnabled => _soundEnabled;

  Future<void> playPlace() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(AssetSource('sounds/place.mp3'));
    } catch (e) {
      // Silent fail if sound asset not found
    }
  }

  Future<void> playMove() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(AssetSource('sounds/move.mp3'));
    } catch (e) {
      // Silent fail
    }
  }

  Future<void> playCapture() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(AssetSource('sounds/capture.mp3'));
    } catch (e) {
      // Silent fail
    }
  }

  Future<void> playWin() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(AssetSource('sounds/win.mp3'));
    } catch (e) {
      // Silent fail
    }
  }

  Future<void> playGameOver() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(AssetSource('sounds/gameover.mp3'));
    } catch (e) {
      // Silent fail
    }
  }

  Future<void> playTurnChange() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(AssetSource('sounds/turn.mp3'));
    } catch (e) {
      // Silent fail
    }
  }

  Future<void> playInvalid() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(AssetSource('sounds/invalid.mp3'));
    } catch (e) {
      // Silent fail
    }
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
