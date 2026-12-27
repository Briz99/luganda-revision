import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luganda_revision/core/course/course_index.dart';
import 'package:luganda_revision/features/course/course_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';

void main() {
  final lessons = [
    for (var n = 1; n <= 3; n++)
      CourseLesson.parse(
        n,
        File('assets/course/lecon_$n.md').readAsStringSync(),
      ),
  ];

  Future<void> pumpPhone(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(course: lessons),
        child: MaterialApp(home: Scaffold(body: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final lesson in lessons) {
    testWidgets('lesson ${lesson.number} renders without error', (
      tester,
    ) async {
      await pumpPhone(tester, LessonScreen(lesson: lesson));
      expect(tester.takeException(), isNull);
      expect(find.byType(Table), findsWidgets);
    });
  }

  testWidgets('the course lists both lessons and opens one', (tester) async {
    await pumpPhone(tester, const CourseScreen());
    expect(find.text('Salutations et politesse'), findsOneWidget);
    await tester.tap(find.text('Se présenter et compter'));
    await tester.pumpAndSettle();
    expect(find.text('Leçon 2'), findsOneWidget);
  });

  testWidgets('typing in the search box lists matching passages', (
    tester,
  ) async {
    await pumpPhone(tester, const CourseScreen());
    await tester.enterText(find.byType(TextField), 'ssebo');
    await tester.pump();
    expect(find.textContaining('passage'), findsOneWidget);
    expect(find.textContaining('Leçon 1'), findsWidgets);
  });

  testWidgets('a search with no match says so', (tester) async {
    await pumpPhone(tester, const CourseScreen());
    await tester.enterText(find.byType(TextField), 'zzzzzz');
    await tester.pump();
    expect(find.text('Aucun passage trouvé.'), findsOneWidget);
  });
}
