// Draws whole screens to build/visuals/ecran-*.png with real fonts, to
// check them by eye. CI keeps them as the "captures" artifact.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luganda_revision/app/app.dart';
import 'package:luganda_revision/core/content/study_card.dart';
import 'package:luganda_revision/core/course/course_index.dart';
import 'package:luganda_revision/core/progress/progress_snapshot.dart';
import 'package:luganda_revision/core/session/practice_planner.dart';
import 'package:luganda_revision/core/session/study_item.dart';
import 'package:luganda_revision/core/srs/review_schedule.dart';
import 'package:luganda_revision/data/progress_store.dart';
import 'package:luganda_revision/features/course/course_screen.dart';
import 'package:luganda_revision/features/session/session_screen.dart';
import 'package:luganda_revision/features/session/session_state.dart';
import 'package:luganda_revision/features/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/helpers/fakes.dart';
import 'render_fonts.dart';

final List<StudyItem> _items = [
  for (final n in [1, 2])
    ...parseLessonFile(
      jsonDecode(File('assets/content/lecon_$n.json').readAsStringSync())
          as Map<String, Object?>,
    ).map(StudyItem.new),
];

final List<CourseLesson> _lessons = [
  for (var n = 1; n <= 2; n++)
    CourseLesson.parse(n, File('assets/course/lecon_$n.md').readAsStringSync()),
];

/// A learner a few days in: some cards seen, a few missed.
String _progress() {
  final now = DateTime(2026, 12, 26, 8);
  var snapshot = const ProgressSnapshot();
  for (final (i, item) in _items.take(14).indexed) {
    snapshot = snapshot.recordReview(
      itemId: item.id,
      grade: i % 5 == 0 ? ReviewGrade.again : ReviewGrade.good,
      now: now,
    );
  }
  snapshot = snapshot.recordReview(
    itemId: _items[0].id,
    grade: ReviewGrade.again,
    now: now,
  );
  return snapshot.toJson();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

typedef _Action = Future<void> Function(WidgetTester tester);

/// Output name, the screen to start from, what to do before the picture.
final _shots = <(String, Widget, _Action)>[
  ('accueil', const RevisionApp(), (_) async {}),
  (
    'fiche',
    const RevisionApp(),
    (t) => _tap(t, find.textContaining('Commencer la séance')),
  ),
  (
    'fiche-reponse',
    const RevisionApp(),
    (t) async {
      await _tap(t, find.textContaining('Commencer la séance'));
      await _tap(t, find.text('Voir la réponse'));
    },
  ),
  (
    'quiz',
    const MaterialApp(
      home: SessionScreen(
        request: PracticeSessionRequest(
          lessons: {1},
          kinds: {ItemKind.quiz},
          size: 5,
        ),
      ),
    ),
    (t) => _tap(t, find.byType(OutlinedButton).first),
  ),
  ('cours', const RevisionApp(), (t) => _tap(t, find.text('Cours').last)),
  ('lecon', const MaterialApp(home: SizedBox()), (_) async {}),
  (
    'progression',
    const RevisionApp(),
    (t) => _tap(t, find.text('Progression').last),
  ),
  ('reglages', const MaterialApp(home: SettingsScreen()), (_) async {}),
];

void main() {
  setUpAll(loadRealFonts);

  for (final dark in [false, true]) {
    for (final (name, screen, action) in _shots) {
      if (dark && !const {'accueil', 'fiche-reponse'}.contains(name)) continue;
      testWidgets('$name ${dark ? 'dark' : 'light'}', (tester) async {
        tester.view
          ..physicalSize = const Size(1080, 2160)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        final app = switch (screen) {
          MaterialApp() when name == 'lecon' => MaterialApp(
            home: LessonScreen(lesson: _lessons.first),
          ),
          MaterialApp(:final home) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorSchemeSeed: const Color(0xFF1F6B3F),
              brightness: dark ? Brightness.dark : Brightness.light,
            ),
            home: home,
          ),
          _ => screen,
        };
        await tester.pumpWidget(
          ProviderScope(
            overrides: testOverrides(
              items: _items,
              course: _lessons,
              now: DateTime(2026, 12, 26, 9),
              progressStore: InMemoryProgressStore(
                name == 'progression' ? _progress() : null,
              ),
            ),
            child: RepaintBoundary(key: key, child: app),
          ),
        );
        await tester.pumpAndSettle();
        await action(tester);
        expect(tester.takeException(), isNull);
        await savePicture(tester, key, 'ecran-$name${dark ? '-dark' : ''}');
      });
    }
  }
}
