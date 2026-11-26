import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'settings_service.dart';

/// Low-latency polyphonic SFX manager using pre-generated arcade WAV assets.
class AudioService {
  AudioService(this._settings);

  final SettingsService _settings;
  static const int _poolSize = 6;
  final List<AudioPlayer> _pool = [];
  int _cursor = 0;
  Future<void>? _initFuture;

  Future<void> init() {
    return _initFuture ??= _doInit();
  }

  Future<void> _doInit() async {
    // Configure global audio session first (isolated so failures never block pool creation).
    // Uses `playback` + `mixWithOthers` on iOS so game SFX play reliably even when
    // the hardware silent switch is enabled, while still mixing with background music.
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
          android: AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
    } catch (e) {
      debugPrint('AudioService: setAudioContext skipped: $e');
    }

    // Create polyphonic player pool
    for (var i = 0; i < _poolSize; i++) {
      try {
        final player = AudioPlayer();
        await player.setPlayerMode(PlayerMode.lowLatency);
        await player.setReleaseMode(ReleaseMode.stop);
        _pool.add(player);
      } catch (e) {
        debugPrint('AudioService: player creation skipped: $e');
        break;
      }
    }
  }

  Future<void> _play(String assetName, {double volume = 1.0}) async {
    if (!_settings.soundEnabled) return;
    await init();
    if (_pool.isEmpty) return;

    final player = _pool[_cursor];
    _cursor = (_cursor + 1) % _pool.length;
    try {
      await player.stop();
      await player.play(
        AssetSource('sounds/$assetName'),
        volume: volume,
      );
    } catch (e) {
      debugPrint('AudioService: playback error ($assetName): $e');
    }
  }

  void playSelect() => _play('select.wav', volume: 0.45);

  void playPop(int combo) {
    final level = combo.clamp(1, 8);
    _play('pop_$level.wav', volume: 0.95);
  }

  void playFail() => _play('fail.wav', volume: 0.7);

  void playTick() => _play('tick.wav', volume: 0.6);

  void playStart() => _play('start.wav', volume: 0.85);

  void playGameOver() => _play('gameover.wav', volume: 0.95);

  void playButton() => _play('button.wav', volume: 0.7);

  void playHint() => _play('hint.wav', volume: 0.85);

  Future<void> dispose() async {
    for (final player in _pool) {
      await player.dispose();
    }
    _pool.clear();
  }
}
