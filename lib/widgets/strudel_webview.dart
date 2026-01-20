import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../services/local_server.dart';
import '../services/strudel_bridge.dart';

// Set to true to see the WebView for debugging
const bool _debugMode = false;

class StrudelWebView extends StatefulWidget {
  final String code;
  final ValueChanged<bool>? onPlayingChanged;

  const StrudelWebView({
    super.key,
    required this.code,
    this.onPlayingChanged,
  });

  @override
  State<StrudelWebView> createState() => StrudelWebViewState();
}

class StrudelWebViewState extends State<StrudelWebView> {
  InAppWebViewController? _controller;
  bool _isReady = false;
  bool _serverStarted = false;
  String? _pendingCode;

  @override
  void initState() {
    super.initState();
    _startServer();
  }

  Future<void> _startServer() async {
    if (kIsWeb) return;

    try {
      await LocalServer.instance.start();
      setState(() {
        _serverStarted = true;
      });
      debugPrint('[Strudel] Server started at ${LocalServer.instance.baseUrl}');
    } catch (e) {
      debugPrint('[Strudel] Server start error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return const SizedBox.shrink();
    }

    // Wait for server to start
    if (!_serverStarted) {
      return _debugMode
          ? Container(
              width: 400,
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.orange, width: 2),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 8),
                    Text(
                      'Starting audio server...',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox.shrink();
    }

    final webView = InAppWebView(
      initialUrlRequest: URLRequest(
        url: WebUri('${LocalServer.instance.baseUrl}/strudel.html'),
      ),
      initialSettings: InAppWebViewSettings(
        // Critical for audio playback
        mediaPlaybackRequiresUserGesture: false,
        allowsInlineMediaPlayback: true,
        javaScriptEnabled: true,
        // Enable debugging
        isInspectable: true,
        // Allow mixed content
        mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
      ),
      onWebViewCreated: (controller) {
        _controller = controller;

        // JavaScript handler for messages from web
        controller.addJavaScriptHandler(
          handlerName: 'FlutterBridge',
          callback: (args) {
            if (args.isNotEmpty) {
              final message = args[0].toString();
              debugPrint('[Strudel] JS message: $message');

              if (message == 'ready') {
                setState(() => _isReady = true);
                if (_pendingCode != null) {
                  _updateCode(_pendingCode!);
                  _pendingCode = null;
                } else if (widget.code.isNotEmpty) {
                  _updateCode(widget.code);
                }
              } else if (message == 'playing') {
                widget.onPlayingChanged?.call(true);
              } else if (message == 'stopped') {
                widget.onPlayingChanged?.call(false);
              }
            }
            return null;
          },
        );
      },
      onLoadStop: (controller, url) {
        debugPrint('[Strudel] Page loaded: $url');
      },
      onConsoleMessage: (controller, consoleMessage) {
        debugPrint('[WebView] ${consoleMessage.message}');
      },
      onReceivedError: (controller, request, error) {
        debugPrint('[Strudel] Error: ${error.description}');
      },
    );

    if (_debugMode) {
      return Container(
        width: 400,
        height: 300,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red, width: 2),
        ),
        child: webView,
      );
    }

    return SizedBox(
      width: 1,
      height: 1,
      child: webView,
    );
  }

  @override
  void didUpdateWidget(StrudelWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.code != widget.code && widget.code.isNotEmpty) {
      _updateCode(widget.code);
    }
  }

  Future<void> _updateCode(String code) async {
    if (kIsWeb) {
      final success = await StrudelBridgeWeb.updateCode(code);
      if (success) {
        widget.onPlayingChanged?.call(true);
      }
      return;
    }

    if (_controller == null || !_isReady) {
      debugPrint('[Strudel] Not ready, queuing code');
      _pendingCode = code;
      return;
    }

    try {
      debugPrint('[Strudel] Sending code...');
      final escapedCode = code
          .replaceAll('\\', '\\\\')
          .replaceAll('`', '\\`')
          .replaceAll('\$', '\\\$');

      await _controller!.evaluateJavascript(source: 'updateCode(`$escapedCode`)');
      debugPrint('[Strudel] Code sent');
    } catch (e) {
      debugPrint('[Strudel] Error: $e');
    }
  }

  Future<void> play() async {
    if (_controller != null) {
      await _controller!.evaluateJavascript(source: 'playAudio()');
    }
  }

  Future<void> pause() async {
    if (_controller != null) {
      await _controller!.evaluateJavascript(source: 'stopAll()');
    }
  }

  /// Validates Strudel code without executing it
  /// Returns a map with 'valid' (bool) and 'error' (String?)
  Future<Map<String, dynamic>> validateCode(String code) async {
    if (_controller == null || !_isReady) {
      // Fallback validation without WebView
      return _localValidate(code);
    }

    try {
      final escapedCode = code
          .replaceAll('\\', '\\\\')
          .replaceAll('`', '\\`')
          .replaceAll('\$', '\\\$');

      final result = await _controller!.evaluateJavascript(
        source: 'JSON.stringify(validateCode(`$escapedCode`))',
      );

      if (result != null) {
        final decoded = result.toString();
        // Remove surrounding quotes if present
        final jsonStr = decoded.startsWith('"') && decoded.endsWith('"')
            ? decoded.substring(1, decoded.length - 1).replaceAll('\\"', '"')
            : decoded;
        final Map<String, dynamic> parsed = Map<String, dynamic>.from(
          Uri.decodeFull(jsonStr).contains('{')
              ? _parseJson(jsonStr)
              : {'valid': false, 'error': 'Parse error'},
        );
        return parsed;
      }
    } catch (e) {
      debugPrint('[Strudel] Validation error: $e');
    }

    return _localValidate(code);
  }

  Map<String, dynamic> _parseJson(String json) {
    try {
      // Simple JSON parsing for {valid: bool, error: string}
      final validMatch = RegExp(r'"valid"\s*:\s*(true|false)').firstMatch(json);
      final errorMatch = RegExp(r'"error"\s*:\s*"([^"]*)"').firstMatch(json);
      final errorNullMatch = RegExp(r'"error"\s*:\s*null').firstMatch(json);

      return {
        'valid': validMatch?.group(1) == 'true',
        'error': errorNullMatch != null ? null : errorMatch?.group(1),
      };
    } catch (e) {
      return {'valid': false, 'error': 'Parse error'};
    }
  }

  Map<String, dynamic> _localValidate(String code) {
    final trimmed = code.trim();
    if (trimmed.isEmpty) {
      return {'valid': false, 'error': 'Code is empty'};
    }
    if (!trimmed.endsWith('.play()')) {
      return {'valid': false, 'error': 'Code should end with .play()'};
    }
    // Basic bracket matching
    int parens = 0, brackets = 0, braces = 0;
    for (final char in trimmed.runes) {
      switch (String.fromCharCode(char)) {
        case '(': parens++; break;
        case ')': parens--; break;
        case '[': brackets++; break;
        case ']': brackets--; break;
        case '{': braces++; break;
        case '}': braces--; break;
      }
      if (parens < 0 || brackets < 0 || braces < 0) {
        return {'valid': false, 'error': 'Unmatched brackets'};
      }
    }
    if (parens != 0 || brackets != 0 || braces != 0) {
      return {'valid': false, 'error': 'Unmatched brackets'};
    }
    return {'valid': true, 'error': null};
  }
}
