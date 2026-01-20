enum CategoryType {
  genre,
  tempo,
  mood,
  instruments,
  texture,
  energy,
}

extension CategoryTypeExtension on CategoryType {
  String get displayName {
    switch (this) {
      case CategoryType.genre:
        return 'GENRE';
      case CategoryType.tempo:
        return 'TEMPO';
      case CategoryType.mood:
        return 'MOOD';
      case CategoryType.instruments:
        return 'INSTRUMENTS';
      case CategoryType.texture:
        return 'TEXTURE';
      case CategoryType.energy:
        return 'ENERGY';
    }
  }

  List<String> get allOptions {
    switch (this) {
      case CategoryType.genre:
        return [
          'Ambient',
          'Techno',
          'Lo-fi',
          'Drum & Bass',
          'House',
          'Experimental',
          'Minimal',
          'IDM',
          'Synthwave',
          'Dub',
        ];
      case CategoryType.tempo:
        return [
          'Very Slow (60 BPM)',
          'Slow (80 BPM)',
          'Medium (100 BPM)',
          'Moderate (120 BPM)',
          'Fast (140 BPM)',
          'Very Fast (160 BPM)',
          'Rapid (180 BPM)',
        ];
      case CategoryType.mood:
        return [
          'Chill',
          'Energetic',
          'Dark',
          'Uplifting',
          'Mysterious',
          'Chaotic',
          'Dreamy',
          'Aggressive',
          'Melancholic',
          'Euphoric',
        ];
      case CategoryType.instruments:
        return [
          'Synths',
          'Drums',
          'Bass',
          'Pads',
          'Arpeggios',
          'Samples',
          'Piano',
          'Strings',
          'Bells',
          'Noise',
        ];
      case CategoryType.texture:
        return [
          'Sparse',
          'Dense',
          'Layered',
          'Minimal',
          'Complex',
          'Glitchy',
          'Smooth',
          'Gritty',
        ];
      case CategoryType.energy:
        return [
          'Building',
          'Peak',
          'Dropping',
          'Steady',
          'Pulsing',
          'Fading',
          'Exploding',
          'Floating',
        ];
    }
  }

  List<String> getRandomOptions(int count, {List<String>? exclude}) {
    final available = allOptions.where((o) => !(exclude?.contains(o) ?? false)).toList();
    available.shuffle();
    return available.take(count).toList();
  }
}

class Category {
  final CategoryType type;
  final List<String> currentOptions;

  const Category({
    required this.type,
    required this.currentOptions,
  });

  Category withNewOptions() {
    return Category(
      type: type,
      currentOptions: type.getRandomOptions(3),
    );
  }

  static Category initial(CategoryType type) {
    return Category(
      type: type,
      currentOptions: type.getRandomOptions(3),
    );
  }
}

class CategorySequence {
  static const List<CategoryType> order = [
    CategoryType.genre,
    CategoryType.tempo,
    CategoryType.mood,
    CategoryType.instruments,
    CategoryType.texture,
    CategoryType.energy,
  ];

  static CategoryType next(CategoryType current) {
    final currentIndex = order.indexOf(current);
    final nextIndex = (currentIndex + 1) % order.length;
    return order[nextIndex];
  }

  static bool isLastInSequence(CategoryType type) {
    return type == order.last;
  }

  static CategoryType get first => order.first;
}
