import 'package:flutter/material.dart';
import '../config/theme.dart';

/// Syntax highlighting colors matching the equalizer pastels
class StrudelSyntaxColors {
  static const comment = CookbookColors.textMuted;
  static const string = CookbookColors.pencilOrange;
  static const number = CookbookColors.pencilGreen;
  static const keyword = CookbookColors.pencilPurple;
  static const function_ = CookbookColors.inkBlue;
  static const operator_ = CookbookColors.inkBrown;
  static const normal = Color(0xFF5C4A3D);
}

/// A TextField with Strudel/JavaScript syntax highlighting
class SyntaxHighlightField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final TextStyle? style;
  final InputDecoration? decoration;
  final void Function(String)? onChanged;

  const SyntaxHighlightField({
    super.key,
    required this.controller,
    this.focusNode,
    this.style,
    this.decoration,
    this.onChanged,
  });

  @override
  State<SyntaxHighlightField> createState() => _SyntaxHighlightFieldState();
}

class _SyntaxHighlightFieldState extends State<SyntaxHighlightField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
    widget.onChanged?.call(widget.controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = widget.style ?? CookbookFonts.typewriter.copyWith(
      fontSize: 11,
      height: 1.5,
    );

    return Stack(
      children: [
        // Highlighted text layer (read-only, behind)
        Positioned.fill(
          child: IgnorePointer(
            child: SingleChildScrollView(
              padding: widget.decoration?.contentPadding ?? const EdgeInsets.symmetric(vertical: 12),
              child: RichText(
                text: _buildHighlightedText(widget.controller.text, baseStyle),
              ),
            ),
          ),
        ),
        // Editable transparent text field (in front)
        TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          style: baseStyle.copyWith(color: Colors.transparent),
          cursorColor: CookbookColors.inkBrown,
          decoration: widget.decoration?.copyWith(
            hintStyle: baseStyle.copyWith(color: CookbookColors.textMuted),
          ) ?? const InputDecoration(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
      ],
    );
  }

  TextSpan _buildHighlightedText(String text, TextStyle baseStyle) {
    if (text.isEmpty) {
      return TextSpan(text: '', style: baseStyle);
    }

    final spans = <TextSpan>[];
    final patterns = <_SyntaxPattern>[
      // Comments (// ...)
      _SyntaxPattern(
        RegExp(r'//.*$', multiLine: true),
        baseStyle.copyWith(color: StrudelSyntaxColors.comment, fontStyle: FontStyle.italic),
      ),
      // Strings ("..." or '...')
      _SyntaxPattern(
        RegExp(r'"[^"]*"|' + r"'[^']*'"),
        baseStyle.copyWith(color: StrudelSyntaxColors.string),
      ),
      // Numbers (including decimals)
      _SyntaxPattern(
        RegExp(r'\b\d+\.?\d*\b'),
        baseStyle.copyWith(color: StrudelSyntaxColors.number),
      ),
      // Strudel functions
      _SyntaxPattern(
        RegExp(r'\b(note|s|stack|slow|fast|gain|room|delay|lpf|hpf|pan|decay|sustain|attack|release|cps|play|hush)\b'),
        baseStyle.copyWith(color: StrudelSyntaxColors.keyword, fontWeight: FontWeight.w600),
      ),
      // Sound names
      _SyntaxPattern(
        RegExp(r'\b(bd|sd|hh|oh|cp|rim|lt|mt|ht|piano|sawtooth|square|triangle|sine)\b'),
        baseStyle.copyWith(color: StrudelSyntaxColors.function_),
      ),
    ];

    // Simple tokenizer - find all matches and sort by position
    final matches = <_Match>[];

    for (final pattern in patterns) {
      for (final match in pattern.regex.allMatches(text)) {
        matches.add(_Match(match.start, match.end, pattern.style));
      }
    }

    // Sort by start position
    matches.sort((a, b) => a.start.compareTo(b.start));

    // Remove overlapping matches (keep first)
    final filtered = <_Match>[];
    int lastEnd = 0;
    for (final match in matches) {
      if (match.start >= lastEnd) {
        filtered.add(match);
        lastEnd = match.end;
      }
    }

    // Build spans
    int currentPos = 0;
    for (final match in filtered) {
      // Add normal text before this match
      if (match.start > currentPos) {
        spans.add(TextSpan(
          text: text.substring(currentPos, match.start),
          style: baseStyle.copyWith(color: StrudelSyntaxColors.normal),
        ));
      }
      // Add highlighted match
      spans.add(TextSpan(
        text: text.substring(match.start, match.end),
        style: match.style,
      ));
      currentPos = match.end;
    }

    // Add remaining text
    if (currentPos < text.length) {
      spans.add(TextSpan(
        text: text.substring(currentPos),
        style: baseStyle.copyWith(color: StrudelSyntaxColors.normal),
      ));
    }

    return TextSpan(children: spans);
  }
}

class _SyntaxPattern {
  final RegExp regex;
  final TextStyle style;

  _SyntaxPattern(this.regex, this.style);
}

class _Match {
  final int start;
  final int end;
  final TextStyle style;

  _Match(this.start, this.end, this.style);
}
