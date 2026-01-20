import 'package:flutter/material.dart';
import '../config/theme.dart';

/// A cookbook-style choice button that looks like a recipe card
class ChoiceButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isDisabled;
  final Color? accentColor;

  const ChoiceButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isDisabled = false,
    this.accentColor,
    // Keep old parameter name for compatibility
    @Deprecated('Use isDisabled instead') Color? glowColor,
  });

  @override
  State<ChoiceButton> createState() => _ChoiceButtonState();
}

class _ChoiceButtonState extends State<ChoiceButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isInteractive = !widget.isDisabled;
    final accentColor = widget.accentColor ?? CookbookColors.pencilOrange;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: isInteractive ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: isInteractive ? widget.onPressed : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          transform: Matrix4.identity()
            ..translate(0.0, _isPressed && isInteractive ? 2.0 : 0.0),
          decoration: BoxDecoration(
            color: widget.isDisabled
                ? CookbookColors.paperDark.withValues(alpha: 0.5)
                : _isHovered
                    ? CookbookColors.paper
                    : CookbookColors.buttonBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.isDisabled
                  ? CookbookColors.textMuted.withValues(alpha: 0.3)
                  : _isHovered
                      ? accentColor
                      : CookbookColors.inkBrown.withValues(alpha: 0.6),
              width: _isHovered ? 2.5 : 2,
            ),
            boxShadow: widget.isDisabled
                ? null
                : [
                    BoxShadow(
                      color: CookbookColors.inkSmudge,
                      blurRadius: _isHovered ? 8 : 4,
                      offset: Offset(2, _isPressed ? 2 : 4),
                    ),
                  ],
          ),
          child: SizedBox(
            height: 50,
            child: Center(
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: CookbookFonts.cursive.copyWith(
                  color: widget.isDisabled
                      ? CookbookColors.textMuted
                      : _isHovered
                          ? accentColor
                          : CookbookColors.inkBrown,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated builder helper (keep for compatibility)
class CookbookAnimatedBuilder extends StatelessWidget {
  final Animation<double> animation;
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const CookbookAnimatedBuilder({
    super.key,
    required this.animation,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedWidget2(
      listenable: animation,
      builder: builder,
      child: child,
    );
  }
}

class AnimatedWidget2 extends AnimatedWidget {
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const AnimatedWidget2({
    super.key,
    required super.listenable,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
