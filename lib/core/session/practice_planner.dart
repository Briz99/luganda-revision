import 'package:luganda_revision/core/content/study_card.dart';
import 'package:luganda_revision/core/random_source.dart';
import 'package:luganda_revision/core/session/study_item.dart';

/// The two kinds of study item, for practice filters.
enum ItemKind {
  flashcard('Fiches'),
  quiz('Quiz');

  new(this.label);

  final String label;
}

ItemKind kindOf(StudyItem item) => switch (item.card) {
  Flashcard() => ItemKind.flashcard,
  QuizCard() => ItemKind.quiz,
};

/// Items for a free practice session, outside spaced repetition: the chosen
/// lessons and kinds, shuffled. Pure and total.
List<StudyItem> planPractice({
  required List<StudyItem> items,
  required Set<int> lessons,
  required Set<ItemKind> kinds,
  required int size,
  required RandomSource random,
}) {
  final pool = [
    for (final item in items)
      if (lessons.contains(item.lesson) && kinds.contains(kindOf(item))) item,
  ];
  return shuffled(pool, random).take(size).toList();
}

/// A shuffled copy of [items] (Fisher-Yates).
List<T> shuffled<T>(List<T> items, RandomSource random) {
  final result = [...items];
  for (var i = result.length - 1; i > 0; i--) {
    final j = random.intStep(0, i);
    final swap = result[i];
    result[i] = result[j];
    result[j] = swap;
  }
  return result;
}
