import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/strudel_state.dart';

/// Displays the musical choices as cooking steps in a recipe
class RecipeSteps extends StatelessWidget {
  final MusicContext musicContext;
  final bool isLoading;

  const RecipeSteps({
    super.key,
    required this.musicContext,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final steps = _buildSteps();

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
            child: steps.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: steps.length + (isLoading ? 1 : 0),
                    itemBuilder: (ctx, index) {
                      if (index == steps.length && isLoading) {
                        return _buildLoadingStep(steps.length + 1);
                      }
                      return _buildStepItem(
                        index + 1,
                        steps[index].category,
                        steps[index].value,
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

  Widget _buildStepItem(int number, String category, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step number with hand-drawn circle
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: CookbookColors.inkBrown,
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                '$number',
                style: CookbookFonts.handwriting.copyWith(
                  fontSize: 18,
                  color: CookbookColors.inkBrown,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Step content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatCategory(category),
                  style: CookbookFonts.body.copyWith(
                    fontSize: 12,
                    color: CookbookColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: CookbookFonts.cursive.copyWith(
                    fontSize: 20,
                    color: CookbookColors.inkBlue,
                  ),
                ),
              ],
            ),
          ),
          // Checkmark
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _HandDrawnCheckmark(size: 20),
          ),
        ],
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

  String _formatCategory(String category) {
    switch (category.toLowerCase()) {
      case 'genre':
        return 'Style of music';
      case 'tempo':
        return 'Speed & rhythm';
      case 'mood':
        return 'Feeling & vibe';
      case 'instruments':
        return 'Sound ingredients';
      case 'texture':
        return 'Layering & density';
      case 'energy':
        return 'Intensity level';
      default:
        return category;
    }
  }

  List<_RecipeStep> _buildSteps() {
    final steps = <_RecipeStep>[];

    if (musicContext.genre != null) {
      steps.add(_RecipeStep('genre', musicContext.genre!));
    }
    if (musicContext.tempo != null) {
      steps.add(_RecipeStep('tempo', musicContext.tempo!));
    }
    if (musicContext.mood != null) {
      steps.add(_RecipeStep('mood', musicContext.mood!));
    }
    if (musicContext.instruments != null) {
      steps.add(_RecipeStep('instruments', musicContext.instruments!));
    }
    if (musicContext.texture != null) {
      steps.add(_RecipeStep('texture', musicContext.texture!));
    }
    if (musicContext.energy != null) {
      steps.add(_RecipeStep('energy', musicContext.energy!));
    }

    return steps;
  }
}

class _RecipeStep {
  final String category;
  final String value;

  _RecipeStep(this.category, this.value);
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
