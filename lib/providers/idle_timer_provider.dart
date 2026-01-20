import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'category_provider.dart';
import 'strudel_provider.dart';
import 'settings_provider.dart';

class IdleTimerState {
  final int secondsRemaining;
  final int totalSeconds;
  final bool isRunning;
  final bool isPaused;

  const IdleTimerState({
    this.secondsRemaining = 120,
    this.totalSeconds = 120,
    this.isRunning = false,
    this.isPaused = false,
  });

  IdleTimerState copyWith({
    int? secondsRemaining,
    int? totalSeconds,
    bool? isRunning,
    bool? isPaused,
  }) {
    return IdleTimerState(
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
    );
  }

  double get progress => totalSeconds > 0 ? secondsRemaining / totalSeconds : 0;

  static const initial = IdleTimerState();
}

class IdleTimerNotifier extends StateNotifier<IdleTimerState> {
  final Ref ref;
  Timer? _timer;
  final Random _random = Random();

  IdleTimerNotifier(this.ref) : super(IdleTimerState.initial);

  void start() {
    if (state.isRunning) return;

    final settings = ref.read(settingsProvider);
    final duration = settings.autoSelectSeconds;

    state = state.copyWith(
      isRunning: true,
      secondsRemaining: duration,
      totalSeconds: duration,
      isPaused: false,
    );

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.isPaused) return;

      // Check if loading - pause timer during API calls
      final strudelState = ref.read(strudelProvider);
      if (strudelState.isLoading) return;

      if (state.secondsRemaining <= 1) {
        _autoSelect();
        reset();
      } else {
        state = state.copyWith(secondsRemaining: state.secondsRemaining - 1);
      }
    });
  }

  void pause() {
    state = state.copyWith(isPaused: true);
  }

  void resume() {
    state = state.copyWith(isPaused: false);
  }

  void reset() {
    final settings = ref.read(settingsProvider);
    final duration = settings.autoSelectSeconds;
    state = state.copyWith(
      secondsRemaining: duration,
      totalSeconds: duration,
    );
  }

  void updateDuration(int seconds) {
    state = state.copyWith(
      secondsRemaining: seconds,
      totalSeconds: seconds,
    );
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    state = IdleTimerState.initial;
  }

  void onUserInteraction() {
    reset();
  }

  /// Force an immediate auto-selection (used for "next track" media key)
  void forceAutoSelect() {
    _autoSelect();
    reset();
  }

  void _autoSelect() {
    final categoryState = ref.read(categoryProvider);
    final options = categoryState.currentOptions;

    if (options.isEmpty) return;

    final randomIndex = _random.nextInt(options.length);
    final randomChoice = options[randomIndex];

    ref.read(strudelProvider.notifier).makeChoice(
      categoryState.currentType,
      randomChoice,
    );

    ref.read(categoryProvider.notifier).advanceToNext();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final idleTimerProvider = StateNotifierProvider<IdleTimerNotifier, IdleTimerState>((ref) {
  return IdleTimerNotifier(ref);
});
