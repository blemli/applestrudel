import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';

class CategoryState {
  final CategoryType currentType;
  final List<String> currentOptions;
  final int completedCycles;

  const CategoryState({
    required this.currentType,
    required this.currentOptions,
    this.completedCycles = 0,
  });

  CategoryState copyWith({
    CategoryType? currentType,
    List<String>? currentOptions,
    int? completedCycles,
  }) {
    return CategoryState(
      currentType: currentType ?? this.currentType,
      currentOptions: currentOptions ?? this.currentOptions,
      completedCycles: completedCycles ?? this.completedCycles,
    );
  }

  static CategoryState initial() {
    final type = CategorySequence.first;
    return CategoryState(
      currentType: type,
      currentOptions: type.getRandomOptions(3),
    );
  }
}

class CategoryNotifier extends StateNotifier<CategoryState> {
  CategoryNotifier() : super(CategoryState.initial());

  void advanceToNext() {
    final isLast = CategorySequence.isLastInSequence(state.currentType);
    final nextType = CategorySequence.next(state.currentType);

    state = state.copyWith(
      currentType: nextType,
      currentOptions: nextType.getRandomOptions(3),
      completedCycles: isLast ? state.completedCycles + 1 : state.completedCycles,
    );
  }

  void refreshOptions() {
    state = state.copyWith(
      currentOptions: state.currentType.getRandomOptions(3),
    );
  }

  void reset() {
    state = CategoryState.initial();
  }
}

final categoryProvider = StateNotifierProvider<CategoryNotifier, CategoryState>((ref) {
  return CategoryNotifier();
});
