import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/strudel_state.dart';

/// Displays the musical choices as cooking steps in a recipe
class RecipeSteps extends StatelessWidget {
  final List<HistoryEntry> history;
  final int currentIndex;
  final bool isLoading;
  final void Function(int)? onStepTap;

  const RecipeSteps({
    super.key,
    required this.history,
    required this.currentIndex,
    this.isLoading = false,
    this.onStepTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recipe title
          Text(
            'Recipe Steps',
            style: CookbookFonts.handwriting.copyWith(
              fontSize: 28,
              color: CookbookColors.inkBrown,
            ),
          ),
          const SizedBox(height: 4),
          CookbookDecorations.handDrawnUnderline(width: 120),
          const SizedBox(height: 20),

          // Steps list
          Expanded(
            child: history.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: history.length + (isLoading ? 1 : 0),
                    itemBuilder: (ctx, index) {
                      if (index == history.length && isLoading) {
                        return _buildLoadingStep(history.length + 1);
                      }
                      final entry = history[index];
                      final isFuture = index > currentIndex;
                      final isCurrent = index == currentIndex;
                      return _buildHistoryStepItem(
                        index + 1,
                        entry.description,
                        isFuture: isFuture,
                        isCurrent: isCurrent,
                        onTap: onStepTap != null ? () => onStepTap!(index) : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.restaurant_menu,
            size: 48,
            color: CookbookColors.textMuted.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Start cooking your\nmusical creation!',
            textAlign: TextAlign.center,
            style: CookbookFonts.cursive.copyWith(
              fontSize: 20,
              color: CookbookColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose your first ingredient\nfrom the options on the right',
            textAlign: TextAlign.center,
            style: CookbookFonts.body.copyWith(
              fontSize: 12,
              color: CookbookColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryStepItem(
    int number,
    String description, {
    required bool isFuture,
    required bool isCurrent,
    VoidCallback? onTap,
  }) {
    final opacity = isFuture ? 0.4 : 1.0;
    final numberColor = isFuture
        ? CookbookColors.textMuted
        : isCurrent
            ? CookbookColors.pencilOrange
            : CookbookColors.inkBrown;
    final textColor = isFuture
        ? CookbookColors.textMuted
        : CookbookColors.inkBlue;
    final borderColor = isCurrent
        ? CookbookColors.pencilOrange
        : isFuture
            ? CookbookColors.textMuted
            : CookbookColors.inkBrown;

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: Opacity(
          opacity: opacity,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Step number with hand-drawn circle
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrent
                        ? CookbookColors.pencilOrange.withValues(alpha: 0.15)
                        : null,
                    border: Border.all(
                      color: borderColor,
                      width: isCurrent ? 3 : 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$number',
                      style: CookbookFonts.handwriting.copyWith(
                        fontSize: 18,
                        color: numberColor,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Step content
                Expanded(
                  child: Text(
                    description,
                    style: CookbookFonts.cursive.copyWith(
                      fontSize: 18,
                      color: textColor,
                    ),
                  ),
                ),
                // Checkmark (only for non-future steps)
                if (!isFuture)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _HandDrawnCheckmark(size: 20),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingStep(int number) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: CookbookColors.pencilOrange,
                width: 2,
              ),
            ),
            child: Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(CookbookColors.pencilOrange),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Mixing ingredients...',
              style: CookbookFonts.cursive.copyWith(
                fontSize: 18,
                color: CookbookColors.pencilOrange,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

}

class _HandDrawnCheckmark extends StatelessWidget {
  final double size;

  const _HandDrawnCheckmark({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _CheckmarkPainter(),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CookbookColors.pencilGreen
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.15, size.height * 0.5)
      ..lineTo(size.width * 0.4, size.height * 0.75)
      ..lineTo(size.width * 0.85, size.height * 0.2);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
