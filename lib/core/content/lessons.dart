/// Lesson titles, as in the course.
const lessonTitles = <int, String>{
  1: 'Salutations et politesse',
  2: 'Se présenter et compter',
  3: 'Au marché et en boda',
};

String lessonTitle(int lesson) => lessonTitles[lesson] ?? 'Leçon $lesson';
