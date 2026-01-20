import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_proxy/shelf_proxy.dart';

/// Local HTTP server that proxies Strudel CDN to avoid CORS issues
class LocalServer {
  static LocalServer? _instance;
  static LocalServer get instance => _instance ??= LocalServer._();

  LocalServer._();

  HttpServer? _server;
  int _port = 0;

  int get port => _port;
  String get baseUrl => 'http://localhost:$_port';
  bool get isRunning => _server != null;

  Future<void> start() async {
    if (_server != null) return;

    // Create proxy handler for strudel.cc
    final strudelProxy = proxyHandler(Uri.parse('https://strudel.cc'));

    final handler = const Pipeline()
        .addMiddleware(_corsMiddleware())
        .addHandler((Request request) async {
          final path = request.url.path;

          // Serve our HTML
          if (path == '' || path == 'index.html' || path == 'strudel.html') {
            return Response.ok(
              strudelHtml,
              headers: {
                'Content-Type': 'text/html; charset=utf-8',
                ..._corsHeaders,
              },
            );
          }

          // Proxy everything else to strudel.cc
          // This handles /latest/strudel.mjs and all its dependencies
          debugPrint('[LocalServer] Proxying: $path');
          final response = await strudelProxy(request);

          // Determine correct content type for JS modules
          final headers = Map<String, String>.from(response.headers);
          headers.addAll(_corsHeaders);

          // Ensure .mjs and .js files have correct MIME type for ES modules
          if (path.endsWith('.mjs') || path.endsWith('.js')) {
            headers['Content-Type'] = 'application/javascript; charset=utf-8';
          }

          return response.change(headers: headers);
        });

    _server = await shelf_io.serve(handler, 'localhost', 0);
    _port = _server!.port;

    debugPrint('[LocalServer] Started on $baseUrl');
  }

  Future<void> stop() async {
    await _server?.close();
    _server = null;
    _port = 0;
  }

  Middleware _corsMiddleware() {
    return (Handler handler) {
      return (Request request) async {
        if (request.method == 'OPTIONS') {
          return Response.ok('', headers: _corsHeaders);
        }
        final response = await handler(request);
        return response.change(headers: {...response.headers, ..._corsHeaders});
      };
    };
  }

  static const _corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': '*',
  };

  // HTML that loads Strudel from our proxy (same origin = no CORS)
  static const String strudelHtml = '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Apple Strudel Audio</title>
  <style>
    html, body {
      margin: 0;
      padding: 10px;
      background: #1a1a2e;
      color: #0f0;
      font-family: monospace;
      font-size: 12px;
    }
    #status {
      padding: 10px;
      background: #000;
      margin-bottom: 10px;
      word-wrap: break-word;
    }
    button {
      background: #0f0;
      color: #000;
      border: none;
      padding: 10px 20px;
      margin: 5px;
      cursor: pointer;
      font-weight: bold;
    }
    button:hover { background: #0a0; }
    .error { color: #f00; }
  </style>
</head>
<body>
  <div id="status">Initializing...</div>
  <div>
    <button onclick="testBeep()">TEST BEEP</button>
    <button onclick="testStrudel()">TEST STRUDEL</button>
    <button onclick="stopAll()">STOP</button>
  </div>

  <script>
    function sendToFlutter(handler, message) {
      if (window.flutter_inappwebview) {
        window.flutter_inappwebview.callHandler(handler, message);
      }
    }

    function setStatus(msg, isError) {
      document.getElementById('status').textContent = msg;
      document.getElementById('status').className = isError ? 'error' : '';
      console.log('[Status] ' + msg);
    }

    let audioCtx = null;
    let currentOsc = null;

    async function initAudio() {
      if (!audioCtx) {
        audioCtx = new (window.AudioContext || window.webkitAudioContext)();
      }
      if (audioCtx.state === 'suspended') {
        await audioCtx.resume();
      }
      return audioCtx;
    }

    window.testBeep = async function() {
      try {
        await initAudio();
        currentOsc = audioCtx.createOscillator();
        const gain = audioCtx.createGain();
        currentOsc.connect(gain);
        gain.connect(audioCtx.destination);
        currentOsc.frequency.value = 440;
        gain.gain.value = 0.3;
        currentOsc.start();
        setStatus('BEEP PLAYING!');
        sendToFlutter('FlutterBridge', 'playing');
        setTimeout(() => {
          if (currentOsc) { currentOsc.stop(); currentOsc = null; }
          setStatus('Beep done');
        }, 2000);
      } catch (e) {
        setStatus('Beep error: ' + e.message, true);
      }
    };

    window.stopAll = function() {
      if (currentOsc) { try { currentOsc.stop(); } catch(e) {} currentOsc = null; }
      if (window.strudelRepl) { try { window.strudelRepl.stop(); } catch(e) {} }
      setStatus('Stopped');
      sendToFlutter('FlutterBridge', 'stopped');
    };

    // Init audio context on load
    initAudio().then(() => {
      setStatus('Audio ready. Loading Strudel...');
      sendToFlutter('FlutterBridge', 'ready');
    });
  </script>

  <script type="module">
    // Use @strudel/web's initStrudel which sets up everything including .play()
    let ready = false;

    async function loadStrudel() {
      try {
        setStatus('Loading Strudel...');

        // initStrudel registers all functions globally and adds .play() to patterns
        const { initStrudel } = await import('https://esm.sh/@strudel/web@1.1.0');

        setStatus('Initializing audio...');
        await initStrudel({
          prebake: async () => {
            // Load default samples
            const { registerSynthSounds, samples } = await import('https://esm.sh/@strudel/webaudio@1.1.0');
            await registerSynthSounds();
          },
        });

        ready = true;
        setStatus('Strudel ready! Click TEST STRUDEL');
        return true;
      } catch (e) {
        setStatus('Load error: ' + e.message, true);
        console.error('Load error:', e);
        return false;
      }
    }

    window.testStrudel = async function() {
      try {
        if (!ready && !await loadStrudel()) return;

        setStatus('Playing test pattern...');

        // After initStrudel, these functions are global
        // Use simple synth sounds that don't need samples
        await note("c3 e3 g3 c4").s("triangle").play();

        setStatus('STRUDEL PLAYING!');
        sendToFlutter('FlutterBridge', 'playing');
      } catch (e) {
        setStatus('Error: ' + e.message, true);
        console.error('Test error:', e);
      }
    };

    // Store last code for resume functionality
    let lastCode = null;

    window.updateCode = async function(code) {
      try {
        if (!ready && !await loadStrudel()) return false;

        // Stop previous pattern
        if (typeof hush === 'function') hush();

        // Store code for resume
        lastCode = code;

        // Evaluate code - initStrudel makes functions available globally
        // The generated code should end with .play() which starts playback
        console.log('Evaluating code:', code);
        await eval(code);

        setStatus('Playing!');
        sendToFlutter('FlutterBridge', 'playing');
        return true;
      } catch (e) {
        setStatus('Error: ' + e.message, true);
        console.error('Code error:', e);
        console.error('Failed code was:', code);
        return false;
      }
    };

    window.playAudio = async function() {
      // Resume by re-evaluating the last code
      if (lastCode) {
        try {
          await eval(lastCode);
          setStatus('Playing!');
          sendToFlutter('FlutterBridge', 'playing');
        } catch (e) {
          setStatus('Resume error: ' + e.message, true);
        }
      } else {
        setStatus('No pattern to resume');
      }
    };

    window.stopAll = function() {
      if (typeof hush === 'function') hush();
      setStatus('Paused');
      sendToFlutter('FlutterBridge', 'stopped');
    };

    // Validate code without executing it
    window.validateCode = function(code) {
      try {
        // Try to parse as JavaScript using Function constructor
        new Function(code);

        // Basic Strudel checks
        const trimmed = code.trim();
        if (!trimmed) {
          return { valid: false, error: 'Code is empty' };
        }

        // Should end with .play() for Strudel
        if (!trimmed.endsWith('.play()')) {
          return { valid: false, error: 'Code should end with .play()' };
        }

        return { valid: true, error: null };
      } catch (e) {
        return { valid: false, error: e.message };
      }
    };

    // Start loading immediately
    loadStrudel();
  </script>
</body>
</html>
''';
}
