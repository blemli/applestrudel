import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/strudel_state.dart';
import '../models/category.dart';

/// Result from Claude API including code, description, and cost
class ClaudeResult {
  final String code;
  final String description;
  final double costUsd;
  final int inputTokens;
  final int outputTokens;

  ClaudeResult({
    required this.code,
    required this.description,
    required this.costUsd,
    required this.inputTokens,
    required this.outputTokens,
  });
}

class ClaudeService {
  final String apiKey;
  static const _baseUrl = 'https://api.anthropic.com/v1/messages';

  // Claude Sonnet 4 pricing (per million tokens)
  static const _inputPricePerMillion = 3.0;
  static const _outputPricePerMillion = 15.0;

  ClaudeService({required this.apiKey});

  Future<ClaudeResult> generateStrudelCode({
    required String currentCode,
    required MusicContext context,
    required CategoryType latestCategory,
    required String latestChoice,
  }) async {
    final prompt = _buildPrompt(
      currentCode: currentCode,
      context: context,
      latestCategory: latestCategory,
      latestChoice: latestChoice,
    );

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: jsonEncode({
        'model': 'claude-sonnet-4-20250514',
        'max_tokens': 2048,
        'messages': [
          {'role': 'user', 'content': prompt}
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw ClaudeServiceException('API error: ${response.statusCode} - ${response.body}');
    }

    final data = jsonDecode(response.body);
    final content = data['content'][0]['text'] as String;

    // Extract usage info
    final usage = data['usage'] as Map<String, dynamic>?;
    final inputTokens = usage?['input_tokens'] as int? ?? 0;
    final outputTokens = usage?['output_tokens'] as int? ?? 0;

    // Calculate cost
    final inputCost = (inputTokens / 1000000) * _inputPricePerMillion;
    final outputCost = (outputTokens / 1000000) * _outputPricePerMillion;
    final totalCost = inputCost + outputCost;

    final parsed = _parseResponse(content);

    return ClaudeResult(
      code: parsed['code']!,
      description: parsed['description']!,
      costUsd: totalCost,
      inputTokens: inputTokens,
      outputTokens: outputTokens,
    );
  }

  String _buildPrompt({
    required String currentCode,
    required MusicContext context,
    required CategoryType latestCategory,
    required String latestChoice,
  }) {
    final contextStr = context.toString();
    final hasExistingCode = currentCode.isNotEmpty;

    final stepCount = _countSteps(context);

    return '''You are a Strudel.cc expert composer. Your job is to BUILD UP music by adding new layers with each user choice.

${hasExistingCode ? '''Current code:
```javascript
$currentCode
```

''' : ''}Musical context:
$contextStr

Latest choice: ${latestCategory.displayName}: $latestChoice
Current layer count: approximately $stepCount

CRITICAL SYNTAX RULES:
- String literals have NO methods! Always wrap in note() or s() FIRST
- WRONG: "c3 e3".slow(2)
- RIGHT: note("c3 e3").slow(2)
- Always end with .play()

${hasExistingCode ? '''IMPORTANT - ADDITIVE BUILDING:
Keep ALL existing layers from the current code and ADD 1-2 new layers based on the latest choice.
Do NOT remove or significantly change existing layers - only add to them!
The music should grow richer and more complex with each selection.
''' : '''STARTING FRESH:
Create a foundation with 2-3 layers to start. Keep it simple but interesting.
'''}

LAYER IDEAS (add based on context):
- Bass: note("c1 ~ c1 eb1").slow(2).s("sawtooth").lpf(300).gain(0.6)
- Kick: s("bd*4").gain(0.8)
- Snare: s("~ sd ~ sd").gain(0.6).room(0.2)
- Hats: s("hh*8").gain(0.3)
- Open hat: s("~ ~ ~ oh").gain(0.25).room(0.4)
- Chords: note("<c3 eb3 g3> <bb2 d3 f3>").slow(4).s("sine").room(0.5).gain(0.4)
- Melody: note("c4 eb4 g4 bb4").slow(3).s("triangle").gain(0.35)
- Arp: note("c3 eb3 g3 bb3 g3 eb3").fast(2).s("square").lpf(1500).gain(0.2)
- Pad: note("c2 eb2 g2").slow(8).s("sine").decay(4).sustain(0.9).room(0.7).gain(0.3)
- Percussion: s("rim*2 ~ cp ~").gain(0.3).delay(0.3)
- Texture: s("hh*16").gain(0.1).hpf(8000).delay(0.5).room(0.8)

Use different .slow() values (3,4,5,7,8) so layers phase and evolve naturally.

Available sounds: piano, sawtooth, square, triangle, sine, bd, sd, hh, cp, oh, lt, mt, ht, rim

Output a JSON object with:
- "code": The Strudel code
- "description": A short 3-5 word recipe step description

Example descriptions: "Added punchy kick drum", "Slowed tempo to 80bpm", "Layered ambient pads", "Funky bassline groove"
${hasExistingCode ? 'Add 1-2 new layers to the existing stack.' : 'For first generation, describe the style/genre foundation.'}

Response format:
{"code": "...", "description": "..."}''';
  }

  Map<String, String> _parseResponse(String response) {
    // Try to parse as JSON first
    try {
      // Find JSON object in response (may be wrapped in markdown)
      final jsonRegex = RegExp(r'\{[\s\S]*?"code"[\s\S]*?"description"[\s\S]*?\}');
      final jsonMatch = jsonRegex.firstMatch(response);

      if (jsonMatch != null) {
        final jsonStr = jsonMatch.group(0)!;
        final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;
        return {
          'code': (parsed['code'] as String).trim(),
          'description': (parsed['description'] as String).trim(),
        };
      }
    } catch (_) {
      // Fall through to legacy parsing
    }

    // Fallback: extract code block and generate description
    final code = _extractCode(response);
    return {
      'code': code,
      'description': 'Musical creation',
    };
  }

  String _extractCode(String response) {
    final codeBlockRegex = RegExp(r'```(?:javascript|js)?\s*([\s\S]*?)```');
    final match = codeBlockRegex.firstMatch(response);

    if (match != null) {
      return match.group(1)?.trim() ?? response.trim();
    }

    return response.trim();
  }

  int _countSteps(MusicContext context) {
    int count = 0;
    if (context.genre != null) count++;
    if (context.tempo != null) count++;
    if (context.mood != null) count++;
    if (context.instruments != null) count++;
    if (context.texture != null) count++;
    if (context.energy != null) count++;
    return count;
  }
}

class ClaudeServiceException implements Exception {
  final String message;
  ClaudeServiceException(this.message);

  @override
  String toString() => message;
}
