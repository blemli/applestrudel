import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/theme.dart';
import '../providers/idle_timer_provider.dart';

class IdleTimerBar extends ConsumerWidget {
  const IdleTimerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(idleTimerProvider);

    if (!timerState.isRunning) {
      return const SizedBox.shrink();
    }

    final timerColor = _getTimerColor(timerState.secondsRemaining);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: CookbookColors.paperDark,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: timerColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.hourglass_bottom,
                size: 16,
                color: timerColor,
              ),
              const SizedBox(width: 8),
              Text(
                _formatTime(timerState.secondsRemaining),
                style: CookbookFonts.handwriting.copyWith(
                  color: timerColor,
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'until chef decides',
                style: CookbookFonts.cursive.copyWith(
                  color: CookbookColors.textMuted,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Progress bar styled like a measuring tape
          SizedBox(
            width: 300,
            child: Stack(
              children: [
                // Background
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: CookbookColors.paperLines.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: CookbookColors.inkBrown.withValues(alpha: 0.2),
                    ),
                  ),
                ),
                // Progress fill
                FractionallySizedBox(
                  widthFactor: timerState.progress,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: timerColor.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    if (minutes > 0) {
      return '$minutes:${secs.toString().padLeft(2, '0')}';
    }
    return '${secs}s';
  }

  Color _getTimerColor(int seconds) {
    if (seconds <= 10) {
      return CookbookColors.inkRed;
    } else if (seconds <= 30) {
      return CookbookColors.pencilOrange;
    } else {
      return CookbookColors.pencilGreen;
    }
  }
}
