import 'dart:js_interop';

@JS('updateStrudelCode')
external JSPromise<JSBoolean> _updateStrudelCode(JSString code);

@JS('startStrudel')
external void _startStrudel();

@JS('stopStrudel')
external void _stopStrudel();

@JS('toggleStrudel')
external JSBoolean _toggleStrudel();

@JS('isStrudelPlaying')
external JSBoolean _isStrudelPlaying();

@JS('isStrudelInitialized')
external JSBoolean _isStrudelInitialized();

@JS('initStrudel')
external JSPromise<JSBoolean> _initStrudel();

class StrudelBridgeWeb {
  static Future<bool> updateCode(String code) async {
    try {
      final result = await _updateStrudelCode(code.toJS).toDart;
      return result.toDart;
    } catch (e) {
      print('[StrudelBridge] Error updating code: $e');
      return false;
    }
  }

  static void start() {
    try {
      _startStrudel();
    } catch (e) {
      print('[StrudelBridge] Error starting: $e');
    }
  }

  static void stop() {
    try {
      _stopStrudel();
    } catch (e) {
      print('[StrudelBridge] Error stopping: $e');
    }
  }

  static bool toggle() {
    try {
      return _toggleStrudel().toDart;
    } catch (e) {
      print('[StrudelBridge] Error toggling: $e');
      return false;
    }
  }

  static bool get isPlaying {
    try {
      return _isStrudelPlaying().toDart;
    } catch (e) {
      return false;
    }
  }

  static bool get isInitialized {
    try {
      return _isStrudelInitialized().toDart;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> initialize() async {
    try {
      final result = await _initStrudel().toDart;
      return result.toDart;
    } catch (e) {
      print('[StrudelBridge] Error initializing: $e');
      return false;
    }
  }
}
