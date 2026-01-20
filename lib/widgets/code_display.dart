import 'package:flutter/material.dart';
import '../config/theme.dart';

class CodeDisplay extends StatelessWidget {
  final String code;
  final bool isLoading;

  const CodeDisplay({
    super.key,
    required this.code,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.neonCyan.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            if (code.isNotEmpty)
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: _buildCodeWithSyntaxHighlighting(code),
                ),
              ),
            if (code.isEmpty && !isLoading)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.music_note,
                      size: 64,
                      color: AppColors.neonCyan.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Make a choice to begin',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            if (isLoading)
              Container(
                color: AppColors.background.withValues(alpha: 0.7),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation(AppColors.neonMagenta),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Claude is composing...',
                        style: TextStyle(
                          color: AppColors.neonMagenta,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCodeWithSyntaxHighlighting(String code) {
    final lines = code.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.asMap().entries.map((entry) {
        final lineNumber = entry.key + 1;
        final line = entry.value;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 40,
              child: Text(
                lineNumber.toString().padLeft(3),
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontFamily: 'JetBrains Mono',
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _highlightLine(line),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _highlightLine(String line) {
    final spans = <TextSpan>[];
    final keywords = ['stack', 'note', 's', 'gain', 'lpf', 'hpf', 'delay', 'room', 'decay', 'sustain', 'cps', 'scope', 'slow', 'fast', 'rev'];
    final functions = ['scope', 'spectrum', 'pianoroll'];

    String remaining = line;
    while (remaining.isNotEmpty) {
      bool matched = false;

      // Check for strings
      final stringMatch = RegExp(r'^"[^"]*"').firstMatch(remaining);
      if (stringMatch != null) {
        spans.add(TextSpan(
          text: stringMatch.group(0),
          style: TextStyle(color: AppColors.neonGreen),
        ));
        remaining = remaining.substring(stringMatch.end);
        matched = true;
        continue;
      }

      // Check for numbers
      final numberMatch = RegExp(r'^\d+\.?\d*').firstMatch(remaining);
      if (numberMatch != null) {
        spans.add(TextSpan(
          text: numberMatch.group(0),
          style: TextStyle(color: AppColors.neonYellow),
        ));
        remaining = remaining.substring(numberMatch.end);
        matched = true;
        continue;
      }

      // Check for keywords
      for (final keyword in keywords) {
        if (remaining.startsWith(keyword) &&
            (remaining.length == keyword.length ||
             !RegExp(r'[a-zA-Z_]').hasMatch(remaining[keyword.length]))) {
          spans.add(TextSpan(
            text: keyword,
            style: TextStyle(color: AppColors.neonCyan),
          ));
          remaining = remaining.substring(keyword.length);
          matched = true;
          break;
        }
      }
      if (matched) continue;

      // Check for visualization functions
      for (final func in functions) {
        if (remaining.startsWith('.$func')) {
          spans.add(TextSpan(
            text: '.$func',
            style: TextStyle(color: AppColors.neonMagenta),
          ));
          remaining = remaining.substring(func.length + 1);
          matched = true;
          break;
        }
      }
      if (matched) continue;

      // Check for comments
      if (remaining.startsWith('//')) {
        spans.add(TextSpan(
          text: remaining,
          style: TextStyle(color: AppColors.textMuted),
        ));
        remaining = '';
        continue;
      }

      // Default: add single character
      spans.add(TextSpan(
        text: remaining[0],
        style: TextStyle(color: AppColors.textPrimary),
      ));
      remaining = remaining.substring(1);
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 14,
          height: 1.6,
        ),
        children: spans,
      ),
    );
  }
}
