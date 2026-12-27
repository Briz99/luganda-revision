import 'package:flutter_test/flutter_test.dart';
import 'package:luganda_revision/core/progress/lesson_progress.dart';
import 'package:luganda_revision/core/progress/progress_snapshot.dart';
import 'package:luganda_revision/core/srs/review_schedule.dart';

import '../helpers/fakes.dart';

void main() {
  final now = DateTime.utc(2027, 2, 1, 9);

  ProgressSnapshot sample() => const ProgressSnapshot()
      .recordReview(itemId: 'card:f1', grade: ReviewGrade.good, now: now)
      .recordReview(itemId: 'card:q1', grade: ReviewGrade.again, now: now);

  test('records schedule and stats', () {
    final snapshot = sample();
    expect(snapshot.states['card:f1']!.intervalDays, 1);
    expect(snapshot.stats['card:f1']!.correct, 1);
    expect(snapshot.stats['card:q1']!.correct, 0);
  });

  test('survives a JSON round trip', () {
    final original = sample();
    final restored = ProgressSnapshot.fromJson(original.toJson());
    expect(restored.states, original.states);
    expect(
      restored.stats['card:f1']!.attempts,
      original.stats['card:f1']!.attempts,
    );
  });

  test('skips malformed entries instead of losing everything', () {
    const text =
        '{"states":{"ok":{"repetitions":1,"easeFactor":2.5,'
        '"intervalDays":1,"dueAt":"2027-02-02T09:00:00.000Z"},'
        '"broken":{"repetitions":"x"}}}';
    final snapshot = ProgressSnapshot.fromJson(text);
    expect(snapshot.states.keys, ['ok']);
  });

  test('an unknown key such as "mistakes" is ignored, not an error', () {
    final snapshot = ProgressSnapshot.fromJson(
      '{"states":{},"mistakes":{"signInverted":2}}',
    );
    expect(snapshot.states, isEmpty);
  });

  test('unreadable text gives an empty snapshot', () {
    expect(ProgressSnapshot.fromJson('not json').states, isEmpty);
    expect(ProgressSnapshot.fromJson('[1,2]').states, isEmpty);
  });

  test('summarises progress by lesson', () {
    final lessons = summariseByLesson(sampleItems, sample());
    expect(lessons.single.lesson, 1);
    expect(lessons.single.itemCount, 2);
    expect(lessons.single.seenCount, 2);
    expect(lessons.single.successRate, 0.5);
  });

  test('lists the most missed items, worst first', () {
    final snapshot = sample().recordReview(
      itemId: 'card:q1',
      grade: ReviewGrade.again,
      now: now,
    );
    final hardest = hardestItems(sampleItems, snapshot);
    expect(hardest.single.item.id, 'card:q1');
    expect(hardest.single.misses, 2);
  });

  test('items never missed are not listed', () {
    expect(hardestItems(sampleItems, const ProgressSnapshot()), isEmpty);
  });
}
