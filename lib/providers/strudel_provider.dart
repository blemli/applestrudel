import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/strudel_state.dart';
import '../models/category.dart';
import '../services/claude_service.dart';
import 'settings_provider.dart';

class StrudelNotifier extends StateNotifier<StrudelState> {
  final Ref ref;

  /// Callback to trigger play after history navigation
  VoidCallback? onHistoryNavigate;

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

    // If viewing past, truncate future history
    List<HistoryEntry> newHistory = [...state.history];
    if (state.isViewingPast) {
      newHistory = newHistory.sublist(0, state.currentHistoryIndex + 1);
    }

    final newContext = state.context.withChoice(category, choice);
    state = state.copyWith(
      isLoading: true,
      context: newContext,
      history: newHistory,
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

      // Create new history entry
      final entry = HistoryEntry(
        code: result.code,
        description: result.description,
        context: newContext,
        timestamp: DateTime.now(),
      );

      final updatedHistory = [...state.history, entry];

      state = state.copyWith(
        code: result.code,
        history: updatedHistory,
        currentHistoryIndex: updatedHistory.length - 1,
        isLoading: false,
        isPlaying: true,
        clearError: true,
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
    state = state.copyWith(code: code);
  }

  /// Navigate to a specific history index
  void goToHistoryIndex(int index) {
    if (index < 0 || index >= state.history.length) return;

    final entry = state.history[index];
    state = state.copyWith(
      code: entry.code,
      context: entry.context,
      currentHistoryIndex: index,
      isPlaying: true,
      clearError: true,
    );

    // Trigger play callback
    onHistoryNavigate?.call();
  }

  /// Go back one step in history
  void goBack() {
    if (state.currentHistoryIndex > 0) {
      goToHistoryIndex(state.currentHistoryIndex - 1);
    }
  }

  /// Go forward one step in history
  void goForward() {
    if (canGoForward) {
      goToHistoryIndex(state.currentHistoryIndex + 1);
    }
  }

  /// Check if can go back
  bool get canGoBack => state.currentHistoryIndex > 0;

  /// Check if can go forward (viewing past)
  bool get canGoForward => state.isViewingPast;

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
