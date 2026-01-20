import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final String? apiKey;
  final int autoSelectMinutes;
  final bool isLoaded;

  const SettingsState({
    this.apiKey,
    this.autoSelectMinutes = 2,
    this.isLoaded = false,
  });

  SettingsState copyWith({
    String? apiKey,
    int? autoSelectMinutes,
    bool? isLoaded,
    bool clearApiKey = false,
  }) {
    return SettingsState(
      apiKey: clearApiKey ? null : (apiKey ?? this.apiKey),
      autoSelectMinutes: autoSelectMinutes ?? this.autoSelectMinutes,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }

  bool get hasApiKey => apiKey != null && apiKey!.isNotEmpty;
  int get autoSelectSeconds => autoSelectMinutes * 60;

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
