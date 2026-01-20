import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/category.dart';

class CategoryHeader extends StatelessWidget {
  final CategoryType category;
  final int completedCycles;

  const CategoryHeader({
    super.key,
    required this.category,
    required this.completedCycles,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ...CategorySequence.order.asMap().entries.map((entry) {
          final index = entry.key;
          final type = entry.value;
          final isCurrent = type == category;
          final isPast = CategorySequence.order.indexOf(category) > index;

          return Row(
            children: [
              _buildIndicator(type, isCurrent, isPast),
              if (index < CategorySequence.order.length - 1)
                Container(
                  width: 24,
                  height: 2,
                  color: isPast
                      ? AppColors.neonCyan.withValues(alpha: 0.5)
                      : AppColors.textMuted.withValues(alpha: 0.3),
                ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildIndicator(CategoryType type, bool isCurrent, bool isPast) {
    return Column(
      children: [
        Container(
          width: isCurrent ? 16 : 12,
          height: isCurrent ? 16 : 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCurrent
                ? AppColors.neonCyan
                : isPast
                    ? AppColors.neonCyan.withValues(alpha: 0.5)
                    : AppColors.surface,
            border: Border.all(
              color: isCurrent
                  ? AppColors.neonCyan
                  : isPast
                      ? AppColors.neonCyan.withValues(alpha: 0.5)
                      : AppColors.textMuted.withValues(alpha: 0.5),
              width: 2,
            ),
            boxShadow: isCurrent ? NeonGlow.cyan(intensity: 0.8) : null,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          type.displayName,
          style: TextStyle(
            color: isCurrent
                ? AppColors.neonCyan
                : isPast
                    ? AppColors.textSecondary
                    : AppColors.textMuted,
            fontSize: 10,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class CurrentCategoryLabel extends StatelessWidget {
  final CategoryType category;

  const CurrentCategoryLabel({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.neonMagenta.withValues(alpha: 0.5),
        ),
        boxShadow: NeonGlow.magenta(intensity: 0.3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIconForCategory(category),
            color: AppColors.neonMagenta,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            'Choose ${category.displayName}',
            style: TextStyle(
              color: AppColors.neonMagenta,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForCategory(CategoryType category) {
    switch (category) {
      case CategoryType.genre:
        return Icons.album;
      case CategoryType.tempo:
        return Icons.speed;
      case CategoryType.mood:
        return Icons.emoji_emotions;
      case CategoryType.instruments:
        return Icons.piano;
      case CategoryType.texture:
        return Icons.layers;
      case CategoryType.energy:
        return Icons.bolt;
    }
  }
}
