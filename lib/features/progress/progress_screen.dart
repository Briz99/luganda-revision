import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luganda_revision/app/providers.dart';
import 'package:luganda_revision/core/content/lessons.dart';
import 'package:luganda_revision/core/progress/lesson_progress.dart';
import 'package:luganda_revision/features/shared/async_views.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class ProgressSummary {
  const new({required this.lessons, required this.hardest});

  final List<LessonProgress> lessons;

  /// The items missed most often.
  final List<HardItem> hardest;
}

final progressSummaryProvider = FutureProvider<ProgressSummary>((ref) async {
  final items = await ref.watch(studyItemsProvider.future);
  final snapshot = await ref.watch(progressProvider.future);
  return ProgressSummary(
    lessons: summariseByLesson(items, snapshot),
    hardest: hardestItems(items, snapshot),
  );
});

class ProgressScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(progressSummaryProvider)) {
        AsyncData(:final value) => _ProgressView(summary: value),
        AsyncError() => RetryView(
          onRetry: () => ref.invalidate(progressSummaryProvider),
        ),
        _ => const LoadingView(),
      };
}

class _ProgressView extends StatelessWidget {
  const new({required this.summary});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsetsDirectional.all(24),
      children: [
        Text('Progression', style: text.headlineMedium),
        const SizedBox(height: 16),
        for (final lesson in summary.lessons) _LessonTile(progress: lesson),
        const SizedBox(height: 24),
        Text('Les plus difficiles', style: text.titleMedium),
        const SizedBox(height: 8),
        if (summary.hardest.isEmpty)
          const Text('Aucune erreur pour l’instant.')
        else
          for (final hard in summary.hardest)
            ListTile(
              contentPadding: EdgeInsetsDirectional.zero,
              leading: CircleAvatar(child: Text('${hard.misses}')),
              title: Text(hard.item.prompt),
              subtitle: Text(
                'Leçon ${hard.item.lesson} · '
                '${hard.misses} réponse${hard.misses > 1 ? 's' : ''} fausse'
                '${hard.misses > 1 ? 's' : ''}',
              ),
            ),
      ],
    );
  }
}

class _LessonTile extends StatelessWidget {
  const new({required this.progress});

  final LessonProgress progress;

  @override
  Widget build(BuildContext context) {
    final rate = progress.successRate;
    final detail = rate == null
        ? 'Pas encore commencée'
        : '${(rate * 100).round()} % de bonnes réponses '
              '(${progress.attempts} réponses)';
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Leçon ${progress.lesson} · ${lessonTitle(progress.lesson)}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress.itemCount == 0
                ? 0
                : progress.seenCount / progress.itemCount,
            semanticsLabel: 'Éléments vus',
          ),
          const SizedBox(height: 4),
          Text('${progress.seenCount} / ${progress.itemCount} vus · $detail'),
        ],
      ),
    );
  }
}
