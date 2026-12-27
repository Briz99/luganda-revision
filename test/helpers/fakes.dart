import 'package:flutter_riverpod/misc.dart';
import 'package:luganda_revision/app/providers.dart';
import 'package:luganda_revision/core/clock.dart';
import 'package:luganda_revision/core/content/study_card.dart';
import 'package:luganda_revision/core/course/course_index.dart';
import 'package:luganda_revision/core/session/study_item.dart';
import 'package:luganda_revision/data/progress_store.dart';
import 'package:luganda_revision/data/reminder_service.dart';
import 'package:luganda_revision/data/settings_store.dart';

class FixedClock implements Clock {
  new(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

const sampleFlashcard = Flashcard(
  id: 'f1',
  lesson: 1,
  front: 'Comment dit-on « merci beaucoup » ?',
  back: 'Webale nnyo.',
);

const sampleQuiz = QuizCard(
  id: 'q1',
  lesson: 1,
  question: 'Que veut dire « Ssebo » ?',
  options: ['Monsieur', 'Madame'],
  correctIndex: 0,
  explanation: 'Ssebo : monsieur. Nnyabo : madame.',
);

const sampleItems = <StudyItem>[
  StudyItem(sampleFlashcard),
  StudyItem(sampleQuiz),
];

/// Records what the app asked of the reminder, without any notification.
class FakeReminderService implements ReminderService {
  new({this.grantPermission = true});

  bool grantPermission;
  int permissionRequests = 0;
  ({int hour, int minute})? scheduled;
  int cancels = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grantPermission;
  }

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async =>
      scheduled = (hour: hour, minute: minute);

  @override
  Future<void> cancel() async {
    scheduled = null;
    cancels++;
  }
}

/// Everything the app needs, faked: in-memory stores, a fixed clock, the
/// sample items and a silent reminder.
List<Override> testOverrides({
  DateTime? now,
  InMemoryProgressStore? progressStore,
  InMemorySettingsStore? settingsStore,
  FakeReminderService? reminder,
  List<StudyItem> items = sampleItems,
  List<CourseLesson> course = const [],
}) => [
  progressStoreProvider.overrideWithValue(
    progressStore ?? InMemoryProgressStore(),
  ),
  settingsStoreProvider.overrideWithValue(
    settingsStore ?? InMemorySettingsStore(),
  ),
  reminderServiceProvider.overrideWithValue(reminder ?? FakeReminderService()),
  clockProvider.overrideWithValue(FixedClock(now ?? DateTime(2027, 1, 1, 9))),
  studyItemsProvider.overrideWith((ref) async => items),
  courseProvider.overrideWith((ref) async => course),
];
