import 'category.dart';

class HistoryEntry {
  final String code;
  final String description;
  final MusicContext context;
  final DateTime timestamp;

  const HistoryEntry({
    required this.code,
    required this.description,
    required this.context,
    required this.timestamp,
  });
}

class MusicContext {
  final String? genre;
  final String? tempo;
  final String? mood;
  final String? instruments;
  final String? texture;
  final String? energy;

  const MusicContext({
    this.genre,
    this.tempo,
    this.mood,
    this.instruments,
    this.texture,
    this.energy,
  });

  MusicContext copyWith({
    String? genre,
    String? tempo,
    String? mood,
    String? instruments,
    String? texture,
    String? energy,
  }) {
    return MusicContext(
      genre: genre ?? this.genre,
      tempo: tempo ?? this.tempo,
      mood: mood ?? this.mood,
      instruments: instruments ?? this.instruments,
      texture: texture ?? this.texture,
      energy: energy ?? this.energy,
    );
  }

  MusicContext withChoice(CategoryType category, String choice) {
    switch (category) {
      case CategoryType.genre:
        return copyWith(genre: choice);
      case CategoryType.tempo:
        return copyWith(tempo: choice);
      case CategoryType.mood:
        return copyWith(mood: choice);
      case CategoryType.instruments:
        return copyWith(instruments: choice);
      case CategoryType.texture:
        return copyWith(texture: choice);
      case CategoryType.energy:
        return copyWith(energy: choice);
    }
  }

  String? getForCategory(CategoryType category) {
    switch (category) {
      case CategoryType.genre:
        return genre;
      case CategoryType.tempo:
        return tempo;
      case CategoryType.mood:
        return mood;
      case CategoryType.instruments:
        return instruments;
      case CategoryType.texture:
        return texture;
      case CategoryType.energy:
        return energy;
    }
  }

  bool get isEmpty =>
      genre == null &&
      tempo == null &&
      mood == null &&
      instruments == null &&
      texture == null &&
      energy == null;

  bool get isComplete =>
      genre != null &&
      tempo != null &&
      mood != null &&
      instruments != null &&
      texture != null &&
      energy != null;

  @override
  String toString() {
    final parts = <String>[];
    if (genre != null) parts.add('- Genre: $genre');
    if (tempo != null) parts.add('- Tempo: $tempo');
    if (mood != null) parts.add('- Mood: $mood');
    if (instruments != null) parts.add('- Instruments: $instruments');
    if (texture != null) parts.add('- Texture: $texture');
    if (energy != null) parts.add('- Energy: $energy');
    return parts.isEmpty ? '(No choices made yet)' : parts.join('\n');
  }

  static const empty = MusicContext();
}

class StrudelState {
  final String code;
  final bool isPlaying;
  final bool isLoading;
  final String? error;
  final MusicContext context;
  final List<HistoryEntry> history;
  final int currentHistoryIndex;

  const StrudelState({
    this.code = '',
    this.isPlaying = false,
    this.isLoading = false,
    this.error,
    this.context = MusicContext.empty,
    this.history = const [],
    this.currentHistoryIndex = -1,
  });

  bool get isViewingPast => history.isNotEmpty && currentHistoryIndex < history.length - 1;

  StrudelState copyWith({
    String? code,
    bool? isPlaying,
    bool? isLoading,
    String? error,
    MusicContext? context,
    List<HistoryEntry>? history,
    int? currentHistoryIndex,
    bool clearError = false,
  }) {
    return StrudelState(
      code: code ?? this.code,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      context: context ?? this.context,
      history: history ?? this.history,
      currentHistoryIndex: currentHistoryIndex ?? this.currentHistoryIndex,
    );
  }

  static const initial = StrudelState();
}
