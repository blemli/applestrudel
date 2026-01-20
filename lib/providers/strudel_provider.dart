import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/strudel_state.dart';
import '../models/category.dart';
import '../services/claude_service.dart';
import 'settings_provider.dart';

class StrudelNotifier extends StateNotifier<StrudelState> {
  final Ref ref;

  StrudelNotifier(this.ref) : super(StrudelState.initial);

  Future<void> makeChoice(CategoryType category, String choice) async {
    final settings = ref.read(settingsProvider);
    if (!settings.hasApiKey) {
      state = state.copyWith(error: 'Please set your Claude API key in settings');
      return;
    }

    // Check daily limit
    if (settings.isOverLimit) {
      state = state.copyWith(error: 'Daily credit limit reached (\$${settings.dailyLimit.toStringAsFixed(2)}). Reset tomorrow or increase limit in settings.');
      return;
    }

    final newContext = state.context.withChoice(category, choice);
    state = state.copyWith(
      isLoading: true,
      context: newContext,
      clearError: true,
    );

    try {
      final claude = ClaudeService(apiKey: settings.apiKey!);
      final result = await claude.generateStrudelCode(
        currentCode: state.code,
        context: newContext,
        latestCategory: category,
        latestChoice: choice,
      );

      // Track credits used
      await ref.read(settingsProvider.notifier).addCreditsUsed(result.costUsd);

      state = state.withNewCode(result.code).copyWith(
        isLoading: false,
        isPlaying: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void setPlaying(bool playing) {
    state = state.copyWith(isPlaying: playing);
  }

  void setCode(String code) {
    state = state.withNewCode(code);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void reset() {
    state = StrudelState.initial;
  }
}

final strudelProvider = StateNotifierProvider<StrudelNotifier, StrudelState>((ref) {
  return StrudelNotifier(ref);
});
