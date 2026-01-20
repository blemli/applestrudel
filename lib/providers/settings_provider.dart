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

  SettingsNotifier() : super(SettingsState.initial) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString(_apiKeyKey);
    final autoSelectMinutes = prefs.getInt(_autoSelectKey) ?? 2;
    state = state.copyWith(
      apiKey: apiKey,
      autoSelectMinutes: autoSelectMinutes,
      isLoaded: true,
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
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
