import 'package:luganda_revision/core/progress/progress_snapshot.dart';
import 'package:luganda_revision/core/session/study_item.dart';
import 'package:meta/meta.dart';

/// Progress summary of one lesson.
@immutable
class LessonProgress {
  const new({
    required this.lesson,
    required this.itemCount,
    required this.seenCount,
    required this.attempts,
    required this.correct,
  });

  final int lesson;
  final int itemCount;
  final int seenCount;
  final int attempts;
  final int correct;

  /// Share of correct answers, or null before any attempt.
  double? get successRate => attempts == 0 ? null : correct / attempts;
}

/// One summary per lesson, in lesson order. Pure.
List<LessonProgress> summariseByLesson(
  List<StudyItem> items,
  ProgressSnapshot snapshot,
) {
  final lessons = {for (final item in items) item.lesson}.toList()..sort();
  return [for (final lesson in lessons) _summarise(lesson, items, snapshot)];
}

LessonProgress _summarise(
  int lesson,
  List<StudyItem> items,
  ProgressSnapshot snapshot,
) {
  final ofLesson = items.where((item) => item.lesson == lesson).toList();
  final stats = [for (final item in ofLesson) ?snapshot.stats[item.id]];
  return LessonProgress(
    lesson: lesson,
    itemCount: ofLesson.length,
    seenCount: stats.length,
    attempts: stats.fold(0, (sum, s) => sum + s.attempts),
    correct: stats.fold(0, (sum, s) => sum + s.correct),
  );
}

/// An item the learner got wrong at least once, for the "hardest" list.
@immutable
class HardItem {
  const new({required this.item, required this.misses});

  final StudyItem item;

  /// Wrong answers so far.
  final int misses;
}

/// The [limit] items missed most often, worst first. Pure.
List<HardItem> hardestItems(
  List<StudyItem> items,
  ProgressSnapshot snapshot, {
  int limit = 5,
}) {
  final hard = [
    for (final item in items)
      if (snapshot.stats[item.id] case final stats?)
        if (stats.attempts - stats.correct > 0)
          HardItem(item: item, misses: stats.attempts - stats.correct),
  ]..sort((a, b) => b.misses.compareTo(a.misses));
  return hard.take(limit).toList();
}
