import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final String? apiKey;
  final int autoSelectMinutes;
  final bool isLoaded;
  final double creditsUsedToday;
  final double dailyLimit;
  final String? lastResetDate;

  const SettingsState({
    this.apiKey,
    this.autoSelectMinutes = 2,
    this.isLoaded = false,
    this.creditsUsedToday = 0.0,
    this.dailyLimit = 1.0, // $1.00 default daily limit
    this.lastResetDate,
  });

  SettingsState copyWith({
    String? apiKey,
    int? autoSelectMinutes,
    bool? isLoaded,
    double? creditsUsedToday,
    double? dailyLimit,
    String? lastResetDate,
    bool clearApiKey = false,
  }) {
    return SettingsState(
      apiKey: clearApiKey ? null : (apiKey ?? this.apiKey),
      autoSelectMinutes: autoSelectMinutes ?? this.autoSelectMinutes,
      isLoaded: isLoaded ?? this.isLoaded,
      creditsUsedToday: creditsUsedToday ?? this.creditsUsedToday,
      dailyLimit: dailyLimit ?? this.dailyLimit,
      lastResetDate: lastResetDate ?? this.lastResetDate,
    );
  }

  bool get hasApiKey => apiKey != null && apiKey!.isNotEmpty;
  int get autoSelectSeconds => autoSelectMinutes * 60;
  bool get isOverLimit => creditsUsedToday >= dailyLimit;
  double get remainingCredits => (dailyLimit - creditsUsedToday).clamp(0.0, dailyLimit);

  static const initial = SettingsState();
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  static const _apiKeyKey = 'claude_api_key';
  static const _autoSelectKey = 'auto_select_minutes';
  static const _creditsUsedKey = 'credits_used_today';
  static const _dailyLimitKey = 'daily_limit';
  static const _lastResetDateKey = 'last_reset_date';

  SettingsNotifier() : super(SettingsState.initial) {
    _loadSettings();
  }

  String get _todayDate {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString(_apiKeyKey);
    final autoSelectMinutes = prefs.getInt(_autoSelectKey) ?? 2;
    final dailyLimit = prefs.getDouble(_dailyLimitKey) ?? 1.0;
    final lastResetDate = prefs.getString(_lastResetDateKey);
    var creditsUsed = prefs.getDouble(_creditsUsedKey) ?? 0.0;

    // Reset credits if it's a new day
    if (lastResetDate != _todayDate) {
      creditsUsed = 0.0;
      await prefs.setDouble(_creditsUsedKey, 0.0);
      await prefs.setString(_lastResetDateKey, _todayDate);
    }

    state = state.copyWith(
      apiKey: apiKey,
      autoSelectMinutes: autoSelectMinutes,
      isLoaded: true,
      creditsUsedToday: creditsUsed,
      dailyLimit: dailyLimit,
      lastResetDate: _todayDate,
    );
  }

  Future<void> setApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyKey, apiKey);
    state = state.copyWith(apiKey: apiKey);
  }

  Future<void> clearApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_apiKeyKey);
    state = state.copyWith(clearApiKey: true);
  }

  Future<void> setAutoSelectMinutes(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_autoSelectKey, minutes);
    state = state.copyWith(autoSelectMinutes: minutes);
  }

  Future<void> setDailyLimit(double limit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_dailyLimitKey, limit);
    state = state.copyWith(dailyLimit: limit);
  }

  Future<void> addCreditsUsed(double amount) async {
    final prefs = await SharedPreferences.getInstance();

    // Check if we need to reset for a new day
    final lastReset = prefs.getString(_lastResetDateKey);
    double currentCredits = state.creditsUsedToday;

    if (lastReset != _todayDate) {
      currentCredits = 0.0;
      await prefs.setString(_lastResetDateKey, _todayDate);
    }

    final newTotal = currentCredits + amount;
    await prefs.setDouble(_creditsUsedKey, newTotal);
    state = state.copyWith(
      creditsUsedToday: newTotal,
      lastResetDate: _todayDate,
    );
  }

  Future<void> resetCreditsUsed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_creditsUsedKey, 0.0);
    await prefs.setString(_lastResetDateKey, _todayDate);
    state = state.copyWith(creditsUsedToday: 0.0, lastResetDate: _todayDate);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
