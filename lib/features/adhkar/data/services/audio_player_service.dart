import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

/// Singleton service managing offline dhikr recitation playback with
/// `audio_session` focus handling and variable speed (`0.75x / 1.0x / 1.25x`).
class AudioPlayerService {
  AudioPlayerService._();

  /// Shared singleton instance.
  static final AudioPlayerService instance = AudioPlayerService._();

  final AudioPlayer _player = AudioPlayer();
  bool _configured = false;

  /// Reactive player state stream exposed to UI widgets.
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  /// Current playback speed multiplier.
  double get speed => _player.speed;

  /// Whether audio is currently playing.
  bool get isPlaying => _player.playing;

  /// Configures the platform audio session for spoken recitation playback.
  Future<void> init() async {
    if (_configured) {
      return;
    }
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
    _configured = true;
  }

  /// Plays a bundled audio [assetPath] with optional speed override.
  Future<void> playAsset(String assetPath, {double? speed}) async {
    await init();
    await _player.setAsset(assetPath);
    if (speed != null) {
      await _player.setSpeed(speed);
    }
    await _player.play();
  }

  /// Resumes current paused audio.
  Future<void> resume() => _player.play();

  /// Pauses playback without resetting position.
  Future<void> pause() => _player.pause();

  /// Stops playback and rewinds to the beginning.
  Future<void> stop() => _player.stop();

  /// Sets playback speed (`0.75`, `1.0`, or `1.25`).
  Future<void> setSpeed(double value) =>
      _player.setSpeed(value.clamp(0.75, 1.25));

  /// Releases underlying player resources.
  Future<void> dispose() => _player.dispose();
}
