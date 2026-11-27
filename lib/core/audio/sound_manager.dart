import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'wav_synthesizer.dart';

/// Cross-platform audio manager using the native method channel (`winmm` on
/// Windows, `SoundPool`/`MediaPlayer` on Android, `AVAudioPlayer` on iOS).
/// Gracefully no-ops in headless tests while recording played sound events.
class SoundManager {
  static const MethodChannel _channel = MethodChannel('super_mario_kingdom/native');

  bool sfxEnabled = true;
  bool bgmEnabled = true;

  final Map<String, Uint8List> _cache = {};
  final List<String> playedLog = [];
  int? _currentBgmWorld;

  Uint8List _getSfxBytes(String key) {
    return _cache.putIfAbsent('sfx_$key', () {
      switch (key) {
        case 'jump':
          return WavSynthesizer.jump();
        case 'coin':
          return WavSynthesizer.coin();
        case 'stomp':
          return WavSynthesizer.stomp();
        case 'powerup':
          return WavSynthesizer.powerUp();
        case 'fireball':
          return WavSynthesizer.fireball();
        case 'brick':
          return WavSynthesizer.brickBreak();
        case 'dash':
          return WavSynthesizer.dash();
        case 'oneup':
          return WavSynthesizer.oneUp();
        case 'hurt':
          return WavSynthesizer.hurt();
        case 'spring':
          return WavSynthesizer.spring();
        case 'boss_hit':
          return WavSynthesizer.bossHit();
        case 'win':
          return WavSynthesizer.win();
        case 'checkpoint':
          return WavSynthesizer.checkpoint();
        default:
          return WavSynthesizer.coin();
      }
    });
  }

  Future<void> playSfx(String key) async {
    playedLog.add(key);
    if (!sfxEnabled) return;
    if (kIsWeb) return;
    try {
      final bytes = _getSfxBytes(key);
      await _channel.invokeMethod('playSfx', {'key': key, 'bytes': bytes});
    } on MissingPluginException {
      // Headless widget/unit test environment
    } catch (_) {
      // Ignore audio device errors gracefully
    }
  }

  Future<void> playBgm(int worldIndex) async {
    _currentBgmWorld = worldIndex;
    if (!bgmEnabled) return;
    if (kIsWeb) return;
    try {
      final bytes = _cache.putIfAbsent(
        'bgm_$worldIndex',
        () => WavSynthesizer.bgmForWorld(worldIndex),
      );
      await _channel.invokeMethod('playBgm', {
        'key': 'w$worldIndex',
        'bytes': bytes,
      });
    } on MissingPluginException {
      // Headless test environment
    } catch (_) {}
  }

  Future<void> stopBgm() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('stopBgm');
    } on MissingPluginException {
      // Headless test environment
    } catch (_) {}
  }

  Future<void> setBgmEnabled(bool enabled) async {
    bgmEnabled = enabled;
    if (!enabled) {
      await stopBgm();
    } else if (_currentBgmWorld != null) {
      await playBgm(_currentBgmWorld!);
    }
  }

  void setSfxEnabled(bool enabled) {
    sfxEnabled = enabled;
  }

  Future<void> toggleFullscreen() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('toggleFullscreen');
    } on MissingPluginException {
      // Headless test environment
    } catch (_) {}
  }
}
