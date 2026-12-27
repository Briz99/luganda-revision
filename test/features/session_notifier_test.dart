import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luganda_revision/core/progress/progress_snapshot.dart';
import 'package:luganda_revision/core/srs/review_schedule.dart';
import 'package:luganda_revision/data/progress_store.dart';
import 'package:luganda_revision/features/session/session_notifier.dart';
import 'package:luganda_revision/features/session/session_state.dart';

import '../helpers/fakes.dart';

const daily = DailySessionRequest();

void main() {
  late InMemoryProgressStore store;
  late ProviderContainer container;

  setUp(() {
    store = InMemoryProgressStore();
    container = ProviderContainer.test(
      overrides: testOverrides(
        progressStore: store,
        now: DateTime.utc(2027, 2),
      ),
    );
  });

  Future<SessionState> session() =>
      container.read(sessionProvider(daily).future);
  SessionNotifier notifier() => container.read(sessionProvider(daily).notifier);
  ProgressSnapshot saved() => ProgressSnapshot.fromJson(store.document!);

  test('a first session introduces new items in content order', () async {
    final state = await session();
    expect(state.queue.map((e) => e.item.id), ['card:f1', 'card:q1']);
    expect(state.queue[1], isA<QuizEntry>());
  });

  test('grading a flashcard persists it and moves on', () async {
    await session();
    notifier().revealFlashcard();
    await notifier().gradeFlashcard(ReviewGrade.good);
    final state = await session();
    expect(state.position, 1);
    expect(state.correct, 1);
    expect(saved().states['card:f1']!.intervalDays, 1);
  });

  test('a wrong quiz answer is recorded and comes back once', () async {
    await session();
    notifier().revealFlashcard();
    await notifier().gradeFlashcard(ReviewGrade.good);
    await notifier().answerQuiz(1);
    expect((await session()).stage, isA<QuizAnswered>());
    expect(saved().states['card:q1']!.repetitions, 0);
    notifier().next();
    final state = await session();
    expect(state.queue, hasLength(3));
    expect(state.queue.last.item.id, 'card:q1');
  });

  test('a right quiz answer ends the session without a retry', () async {
    await session();
    notifier().revealFlashcard();
    await notifier().gradeFlashcard(ReviewGrade.good);
    await notifier().answerQuiz(0);
    notifier().next();
    final state = await session();
    expect(state.isFinished, isTrue);
    expect(state.correct, 2);
    expect(saved().stats['card:q1']!.correct, 1);
  });

  test('a failed flashcard comes back once at the end', () async {
    await session();
    notifier().revealFlashcard();
    await notifier().gradeFlashcard(ReviewGrade.again);
    final state = await session();
    expect(state.queue, hasLength(3));
    expect(state.queue.last.item.id, 'card:f1');
  });
}
