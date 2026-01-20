import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/strudel_state.dart';
import '../models/category.dart';

class ClaudeService {
  final String apiKey;
  static const _baseUrl = 'https://api.anthropic.com/v1/messages';

  ClaudeService({required this.apiKey});

  Future<String> generateStrudelCode({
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
        'max_tokens': 1024,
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

    return _extractCode(content);
  }

  String _buildPrompt({
    required String currentCode,
    required MusicContext context,
    required CategoryType latestCategory,
    required String latestChoice,
  }) {
    final contextStr = context.toString();
    final hasExistingCode = currentCode.isNotEmpty;

    return '''You are a Strudel.cc live coding expert. ${hasExistingCode ? 'Modify the existing' : 'Generate'} Strudel patterns based on the user's musical choices.

${hasExistingCode ? '''Current code:
```javascript
$currentCode
```

''' : ''}Musical context:
$contextStr

Latest choice: ${latestCategory.displayName}: $latestChoice

Rules:
1. Output ONLY valid Strudel.cc code inside a code block, no explanations
2. ${hasExistingCode ? 'Evolve the pattern naturally based on the new choice - don\'t restart from scratch' : 'Create an interesting initial pattern'}
3. CRITICAL: String literals have NO methods! Always wrap in note() or s() FIRST, then chain methods
   WRONG: "c3 e3 g3".slow(2)
   RIGHT: note("c3 e3 g3").slow(2)
4. Always end the main pattern chain with .play() to start playback
5. Keep patterns musical and cohesive
6. Match the mood and energy level specified
7. Use .cps(tempo/120/2) to set tempo (extract BPM number from tempo choice)
8. Use sounds: piano, sawtooth, square, triangle, sine, bd, sd, hh, cp, oh, lt, mt, ht, rim
9. Keep code concise (5-15 lines)
10. Use stack() to layer multiple patterns
11. Add effects like .lpf(), .hpf(), .delay(), .room() for texture

Example patterns:

Ambient:
```javascript
stack(
  note("c3 eb3 g3 bb3").slow(4).s("sine").decay(2).sustain(0.8).room(0.8),
  note("c2").slow(8).s("triangle").gain(0.3)
).cps(60/120/2).play()
```

Techno:
```javascript
stack(
  s("bd*4").gain(0.9),
  s("~ hh*2 ~ hh*3").gain(0.4).delay(0.3),
  s("~ ~ cp ~").room(0.2),
  note("c2 ~ c2 c2").fast(2).s("sawtooth").lpf(600).decay(0.1)
).cps(130/120/2).play()
```

Generate the code now:''';
  }

  String _extractCode(String response) {
    final codeBlockRegex = RegExp(r'```(?:javascript|js)?\s*([\s\S]*?)```');
    final match = codeBlockRegex.firstMatch(response);

    if (match != null) {
      return match.group(1)?.trim() ?? response.trim();
    }

    return response.trim();
  }
}

class ClaudeServiceException implements Exception {
  final String message;
  ClaudeServiceException(this.message);

  @override
  String toString() => message;
}
