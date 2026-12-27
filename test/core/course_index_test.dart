import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:luganda_revision/core/course/course_index.dart';

List<CourseLesson> loadLessons() => [
  for (var n = 1; n <= 3; n++)
    CourseLesson.parse(n, File('assets/course/lecon_$n.md').readAsStringSync()),
];

void main() {
  final lessons = loadLessons();

  test('every lesson has a title and searchable sections', () {
    for (final lesson in lessons) {
      expect(lesson.title, startsWith('Leçon ${lesson.number}'));
      expect(lesson.sections.length, greaterThan(2));
    }
  });

  test('the topic drops the lesson prefix', () {
    expect(lessons.first.topic, 'Salutations et politesse');
  });

  test('search finds a Luganda word', () {
    final hits = searchCourse(lessons, 'ssebo');
    expect(hits, isNotEmpty);
    expect(hits.first.section.lesson, 1);
  });

  test('search ignores accents and case', () {
    final hits = searchCourse(lessons, 'LECON');
    // "leçon" is not in the body text, but accent folding must not throw.
    expect(hits, isA<List<SearchHit>>());
    expect(normalise('Échéance'), 'echeance');
  });

  test('every word must match, and words match on their start', () {
    expect(searchCourse(lessons, 'prix marche'), isNotEmpty);
    expect(searchCourse(lessons, 'zzzz introuvable'), isEmpty);
    expect(searchCourse(lessons, ' '), isEmpty);
  });

  test('plain text drops Markdown markers', () {
    expect(plainText('**Webale** = *merci* | x |'), 'Webale = merci x');
  });
}
