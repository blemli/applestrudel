// Stub implementation for non-web platforms

class StrudelBridgeWeb {
  static Future<bool> updateCode(String code) async {
    print('[StrudelBridge] Not implemented on this platform');
    return false;
  }

  static void start() {
    print('[StrudelBridge] Not implemented on this platform');
  }

  static void stop() {
    print('[StrudelBridge] Not implemented on this platform');
  }

  static bool toggle() {
    print('[StrudelBridge] Not implemented on this platform');
    return false;
  }

  static bool get isPlaying => false;

  static bool get isInitialized => false;

  static Future<bool> initialize() async {
    print('[StrudelBridge] Not implemented on this platform');
    return false;
  }
}
