import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:luganda_revision/app/providers.dart';
import 'package:luganda_revision/core/content/study_card.dart';
import 'package:luganda_revision/core/random_source.dart';
import 'package:luganda_revision/core/session/practice_planner.dart';
import 'package:luganda_revision/core/session/session_planner.dart';
import 'package:luganda_revision/core/session/study_item.dart';
import 'package:luganda_revision/core/srs/review_schedule.dart';
import 'package:luganda_revision/features/session/session_state.dart';

/// One session per request: the daily session or a free practice.
final AsyncNotifierProviderFamily<SessionNotifier, SessionState, SessionRequest>
sessionProvider = AsyncNotifierProvider.autoDispose
    .family<SessionNotifier, SessionState, SessionRequest>(SessionNotifier.new);

/// Drives one review session. Every answer is recorded through
/// [ProgressNotifier.record] before the screen moves on; a failed item comes
/// back once at the end of the session.
class SessionNotifier extends AsyncNotifier<SessionState> {
  new(this.request);

  final SessionRequest request;

  late RandomSource _random;
  final Set<String> _requeued = {};

  @override
  Future<SessionState> build() async {
    final items = await ref.watch(studyItemsProvider.future);
    // Read, not watch: recording progress must not restart the session.
    final snapshot = await ref.read(progressProvider.future);
    final now = ref.read(clockProvider).now();
    _random = RandomSource(now.microsecondsSinceEpoch);
    final plan = switch (request) {
      DailySessionRequest() => planSession(
        items: items,
        states: snapshot.states,
        now: now,
      ),
      PracticeSessionRequest(:final lessons, :final kinds, :final size) =>
        planPractice(
          items: items,
          lessons: lessons,
          kinds: kinds,
          size: size,
          random: _random,
        ),
    };
    return SessionState(queue: [for (final item in plan) _entryFor(item)]);
  }

  void revealFlashcard() {
    final session = state.value;
    if (session == null || session.isFinished) return;
    if (session.current is! FlashcardEntry) return;
    state = AsyncData(session.copyWith(stage: const FlashcardRevealed()));
  }

  Future<void> gradeFlashcard(ReviewGrade grade) async {
    final session = state.value;
    if (session == null || session.stage is! FlashcardRevealed) return;
    await _record(session.current, grade);
    if (!ref.mounted) return;
    final failed = grade == ReviewGrade.again;
    _advance(_counted(session, isCorrect: !failed), failed: failed);
  }

  Future<void> answerQuiz(int chosenIndex) async {
    final session = state.value;
    if (session == null || session.stage is! Answering) return;
    final entry = session.current;
    if (entry is! QuizEntry) return;
    final isCorrect = chosenIndex == entry.card.correctIndex;
    await _record(entry, isCorrect ? ReviewGrade.good : ReviewGrade.again);
    if (!ref.mounted) return;
    state = AsyncData(
      _counted(session, isCorrect: isCorrect).copyWith(
        stage: QuizAnswered(chosenIndex: chosenIndex, isCorrect: isCorrect),
      ),
    );
  }

  /// Leaves an answered quiz for the next entry.
  void next() {
    final session = state.value;
    if (session == null) return;
    final stage = session.stage;
    if (stage is! QuizAnswered) return;
    _advance(session, failed: !stage.isCorrect);
  }

  void _advance(SessionState session, {required bool failed}) {
    final item = session.current.item;
    final retry = failed && _requeued.add(item.id);
    state = AsyncData(
      session.copyWith(
        queue: retry ? [...session.queue, _entryFor(item)] : null,
        position: session.position + 1,
        stage: const Answering(),
      ),
    );
  }

  SessionState _counted(SessionState session, {required bool isCorrect}) =>
      session.copyWith(
        answered: session.answered + 1,
        correct: session.correct + (isCorrect ? 1 : 0),
      );

  Future<void> _record(SessionEntry entry, ReviewGrade grade) {
    final progress = ref.read(progressProvider.notifier);
    return switch (request) {
      DailySessionRequest() => progress.record(
        itemId: entry.item.id,
        grade: grade,
      ),
      PracticeSessionRequest() => progress.recordPractice(
        itemId: entry.item.id,
        wasCorrect: grade != ReviewGrade.again,
      ),
    };
  }

  SessionEntry _entryFor(StudyItem item) => switch (item.card) {
    final Flashcard card => FlashcardEntry(item, card),
    final QuizCard card => QuizEntry(
      item,
      card,
      shuffled([for (var i = 0; i < card.options.length; i++) i], _random),
    ),
  };
}
