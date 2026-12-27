import 'package:luganda_revision/core/content/study_card.dart';
import 'package:meta/meta.dart';

/// Anything the learner reviews: a flashcard or a quiz question.
@immutable
class StudyItem {
  const new(this.card);

  final StudyCard card;

  /// Key of the item's review state: the card id, which never changes.
  String get id => 'card:${card.id}';

  int get lesson => card.lesson;

  /// The question shown to the learner.
  String get prompt => card.prompt;
}
