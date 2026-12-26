import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bridges game audio cues to Android's native SoundPool/MediaPlayer channel.
/// Safely degrades to no-ops on Web and unit-test environments.
class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  static const MethodChannel _channel = MethodChannel(
    'com.yagiz.prenseskurtarma/audio',
  );

  bool _muted = false;
  bool get isMuted => _muted;

  bool get _supportsNativeChannel =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> playSfx(String name) async {
    if (_muted || !_supportsNativeChannel) return;
    try {
      await _channel.invokeMethod<void>('playSfx', {'name': name});
    } catch (_) {
      // Ignore missing platform bindings during tests or non-Android runs.
    }
  }

  Future<void> startBgm() async {
    if (!_supportsNativeChannel) return;
    try {
      await _channel.invokeMethod<void>('startBgm');
    } catch (_) {}
  }

  Future<void> stopBgm() async {
    if (!_supportsNativeChannel) return;
    try {
      await _channel.invokeMethod<void>('stopBgm');
    } catch (_) {}
  }

  Future<void> toggleMute() async {
    _muted = !_muted;
    if (!_supportsNativeChannel) return;
    try {
      await _channel.invokeMethod<void>('setMuted', {'muted': _muted});
    } catch (_) {}
  }
}
