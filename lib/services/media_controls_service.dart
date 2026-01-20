import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Service to handle macOS media controls (play/pause/next from keyboard and control center)
class MediaControlsService {
  static const _channel = MethodChannel('com.applestrudel/media_controls');

  static VoidCallback? onPlay;
  static VoidCallback? onPause;
  static VoidCallback? onPlayPause;
  static VoidCallback? onNext;
  static VoidCallback? onPrevious;

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    _channel.setMethodCallHandler((call) async {
      debugPrint('[MediaControls] Received: ${call.method}');
      switch (call.method) {
        case 'play':
          onPlay?.call();
          break;
        case 'pause':
          onPause?.call();
          break;
        case 'playPause':
          onPlayPause?.call();
          break;
        case 'next':
          onNext?.call();
          break;
        case 'previous':
          onPrevious?.call();
          break;
      }
    });

    try {
      await _channel.invokeMethod('initialize');
      debugPrint('[MediaControls] Initialized');
    } catch (e) {
      debugPrint('[MediaControls] Init error: $e');
    }
  }

  static Future<void> setPlayingState(bool isPlaying) async {
    try {
      await _channel.invokeMethod('setPlayingState', {'isPlaying': isPlaying});
    } catch (e) {
      debugPrint('[MediaControls] setPlayingState error: $e');
    }
  }

  static Future<void> setNowPlaying({
    required String title,
    String? artist,
  }) async {
    try {
      await _channel.invokeMethod('setNowPlaying', {
        'title': title,
        'artist': artist ?? 'Apple Strudel',
      });
    } catch (e) {
      debugPrint('[MediaControls] setNowPlaying error: $e');
    }
  }
}
